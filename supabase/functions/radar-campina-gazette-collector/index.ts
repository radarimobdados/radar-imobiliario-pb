import { createClient } from "npm:@supabase/supabase-js@2";
import * as pdfjsLib from "npm:pdfjs-dist@4.10.38/legacy/build/pdf.mjs";

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Content-Type": "application/json",
};
const admin = createClient(
  Deno.env.get("SUPABASE_URL")!,
  Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
  { auth: { persistSession: false } },
);
const SOURCE_NAME = "Prefeitura de Campina Grande - Semanário Oficial";
const INDEX_URL = "https://campinagrande.pb.gov.br/category/semanario-oficial/";
const MAX_DOCUMENTS = 12;
const MAX_PAGES_PER_PDF = 180;
const KEYWORDS = [
  "alvará de construção", "licença para construção", "licenciamento de obra",
  "habite-se", "incorporação imobiliária", "condomínio residencial",
  "empreendimento residencial", "loteamento", "edificação multifamiliar",
  "aprovação de projeto arquitetônico", "regularização de edificação",
  "secretaria de obras", "departamento de normas e regulamentações",
];

function cleanHtml(value: string): string {
  return value.replace(/<script[\s\S]*?<\/script>/gi, " ")
    .replace(/<style[\s\S]*?<\/style>/gi, " ")
    .replace(/<[^>]+>/g, " ").replace(/&nbsp;|&#160;/gi, " ")
    .replace(/&amp;/gi, "&").replace(/&quot;/gi, '"')
    .replace(/&#39;|&apos;/gi, "'").replace(/&lt;/gi, "<")
    .replace(/&gt;/gi, ">").replace(/\s+/g, " ").trim();
}
function normalize(value: string): string {
  return value.normalize("NFD").replace(/[\u0300-\u036f]/g, "")
    .toLowerCase().replace(/[^a-z0-9]+/g, " ").trim().replace(/\s+/g, " ");
}
async function sha256(value: string | Uint8Array): Promise<string> {
  const bytes = typeof value === "string" ? new TextEncoder().encode(value) : value;
  const digest = await crypto.subtle.digest("SHA-256", bytes);
  return Array.from(new Uint8Array(digest)).map((x) => x.toString(16).padStart(2, "0")).join("");
}
function anchors(html: string, baseUrl: string): { url: string; text: string }[] {
  const out: { url: string; text: string }[] = [];
  for (const match of html.matchAll(/<a\b[^>]*href=["']([^"']+)["'][^>]*>([\s\S]*?)<\/a>/gi)) {
    try {
      out.push({ url: new URL(match[1], baseUrl).toString(), text: cleanHtml(match[2]) });
    } catch { /* ignore malformed links */ }
  }
  return out;
}
function extractSnippets(text: string, terms: string[]): string[] {
  const normalized = normalize(text);
  const snippets: string[] = [];
  for (const term of terms) {
    const needle = normalize(term);
    let from = 0;
    let count = 0;
    while (count < 3) {
      const at = normalized.indexOf(needle, from);
      if (at < 0) break;
      const start = Math.max(0, at - 280);
      const end = Math.min(text.length, at + needle.length + 420);
      snippets.push(text.slice(start, end).replace(/\s+/g, " ").trim());
      from = at + needle.length;
      count++;
    }
  }
  return [...new Set(snippets)].slice(0, 30);
}
async function fetchText(url: string): Promise<string> {
  const response = await fetch(url, {
    headers: { "User-Agent": "RadarImobiliarioPB/1.0 (municipal public records)", "Accept": "text/html,application/xhtml+xml" },
    signal: AbortSignal.timeout(18000),
    redirect: "follow",
  });
  if (!response.ok) throw new Error("HTML HTTP " + response.status + " for " + url);
  return await response.text();
}
async function parsePdf(url: string): Promise<{ text: string; pageCount: number; bytes: number; hash: string }> {
  const response = await fetch(url, {
    headers: { "User-Agent": "RadarImobiliarioPB/1.0 (municipal public records)", "Accept": "application/pdf,*/*" },
    signal: AbortSignal.timeout(30000),
    redirect: "follow",
  });
  if (!response.ok) throw new Error("PDF HTTP " + response.status + " for " + url);
  const bytes = new Uint8Array(await response.arrayBuffer());
  const pdf = await (pdfjsLib as any).getDocument({
    data: bytes, useWorkerFetch: false, isEvalSupported: false, disableFontFace: true,
  }).promise;
  const pageCount = Math.min(pdf.numPages, MAX_PAGES_PER_PDF);
  const pages: string[] = [];
  for (let pageNo = 1; pageNo <= pageCount; pageNo++) {
    const page = await pdf.getPage(pageNo);
    const content = await page.getTextContent();
    pages.push(content.items.map((item: any) => item.str ?? "").join(" "));
  }
  return { text: pages.join("\n"), pageCount: pdf.numPages, bytes: bytes.length, hash: await sha256(bytes) };
}

function slugKey(value: string): string {
  return normalize(value).replace(/\s+/g, "-").slice(0, 100) || "unknown";
}
async function discoverGazetteCandidates(
  text: string,
  municipalityId: string,
  sourceId: string,
  documentTitle: string,
  pdfUrl: string,
  documentHash: string,
  existingCandidates: any[],
): Promise<{ inserted: number; updated: number; names: string[] }> {
  let inserted = 0, updated = 0;
  const names: string[] = [];
  const seen = new Set<string>();
  const matches = [...text.matchAll(/\b(\d{2}\.\d{3}\.\d{3}\/\d{4}-\d{2})\b/g)];
  for (let matchIndex = 0; matchIndex < matches.length; matchIndex++) {
    const match = matches[matchIndex];
    const cnpj = match[1].replace(/\D/g, "");
    const at = match.index ?? 0;
    const before = text.slice(Math.max(0, at - 320), at);
    const afterEnd = Math.min(matches[matchIndex + 1]?.index ?? text.length, at + 1200);
    const after = text.slice(at, afterEnd);
    const context = before + " " + after;
    const normalizedContext = normalize(after);
    const residentialContext = /(edificacao multifamiliar|empreendimento residencial|condominio residencial|unidades habitacionais|apartamentos|casas|condominio vertical residencial)/.test(normalizedContext);
    const commercialContext = /(edificio comercial|centro comercial|galeria comercial|shopping|mall|salas comerciais|lojas comerciais)/.test(normalizedContext);
    if (!residentialContext && !commercialContext) continue;

    const companyMatches = [...before.matchAll(/([A-ZÀ-Ü0-9][A-ZÀ-Ü0-9 .&'/-]{4,130}(?:LTDA|SPE|EIRELI|S\/A))/g)];
    let company = companyMatches.length ? companyMatches[companyMatches.length - 1][1].replace(/\s+/g, " ").trim() : null;
    if (!company) continue;
    company = company.replace(/^PB\.?\s*/i, "").replace(/^\d{1,3}\.\d{3}\/20\d{2}\.\s*/i, "").trim();
    if (!/(SPE|CONSTRUTORA|CONSTRUCOES|CONSTRUÇÕES|CONSTRUCAO|CONSTRUÇÃO|INCORPORADORA|INCORPORACAO|INCORPORAÇÃO)/i.test(company)) continue;

    let projectName = company
      .replace(/^LICENCIAMENTO AMBIENTAL\s+/i, "")
      .replace(/\s+(?:AM\s+LMF|CONSTRUCOES|CONSTRUÇÕES|CONSTRUCAO|CONSTRUÇÃO|CONSTRUTORA|EMPREENDIMENTOS|INCORPORACOES|INCORPORAÇÕES|INCORPORAÇÃO|SPE|LTDA|EIRELI|S\/A).*$/i, "")
      .replace(/[\s-]+$/g, "").trim();
    if (projectName.length < 5 || /^(PLANO|ALPHA|PINHEIRO|CONSTRUTORA|CONSTRUCAO|CONSTRUÇÕES|JSE E PIRES)$/i.test(projectName)) {
      projectName = (commercialContext ? "Edifício comercial - " : "Edifício multifamiliar - ") + company;
    }

    const addressMatch = after.match(/(?:Rua|Avenida|Av\.|Travessa|Estrada|Loteamento|Quadra)\s+[^.;\n]{5,180}/i);
    const address = addressMatch?.[0]?.replace(/\s+/g, " ").trim() ?? null;
    const unitsMatch = after.match(/\b(\d{1,4})\s*(?:unidades|apartamentos|apartamento|casas)\b/i);
    const areaMatch = after.match(/\b([\d.]+(?:,[\d]{1,2})?)\s*m(?:²|2)\b/i);
    const processMatch = after.match(/(?:processo|protocolo)\s*(?:n[º°.]?\s*)?(\d{1,4}\/20\d{2})/i);
    const licenseMatch = after.match(/(?:licen[çc]a)\s*(?:n[º°.]?\s*)?(\d{1,4}\/20\d{2})/i);
    let stage = "licenciamento municipal mencionado";
    if (/licenca de instalacao.{0,100}(concedida|emitida|deferida)/i.test(after)) stage = "licença de instalação concedida";
    else if (/licenca previa.{0,100}(concedida|emitida|deferida)/i.test(after)) stage = "licença prévia concedida";
    else if (/licenca de operacao.{0,100}(concedida|emitida|deferida)/i.test(after)) stage = "licença de operação concedida";
    else if (/requer|solicita|solicitou|pedido de licenca/i.test(after)) stage = "requerimento de licença";
    const externalKey = "gazette-cnpj:" + cnpj + ":" + slugKey(address ?? projectName);
    if (seen.has(externalKey)) continue;
    seen.add(externalKey);
    const rawClaims = {
      cnpj,
      company_name: company,
      project_name_claim: projectName,
      claimed_units: unitsMatch ? Number(unitsMatch[1]) : null,
      claimed_built_area_m2: areaMatch ? Number(areaMatch[1].replace(/\./g, "").replace(",", ".")) : null,
      process_number: processMatch?.[1] ?? null,
      license_number: licenseMatch?.[1] ?? null,
      evidence_type: "municipal_official_gazette",
      property_type_hint: commercialContext && !residentialContext ? "commercial" : "residential",
      document_title: documentTitle,
      document_url: pdfUrl,
      document_sha256: documentHash,
      text_excerpt: context.slice(0, 1800),
      note: "Candidato descoberto automaticamente em ato municipal. Requerimento não equivale a licença concedida; não comprova estoque comercial.",
    };
    const existingCandidate = existingCandidates.find((c: any) => {
      const oldCnpj = String(c.raw_claims?.cnpj ?? "").replace(/\\D/g, "");
      const sameAddress = !!address && !!c.claimed_address &&
        (normalize(c.claimed_address).includes(normalize(address)) || normalize(address).includes(normalize(c.claimed_address)));
      const sameName = normalize(c.candidate_name) === normalize(projectName) ||
        normalize(c.candidate_name).replace(/^(residencial|condominio|edificio)\\s+/,"") === normalize(projectName).replace(/^(residencial|condominio|edificio)\\s+/,"");
      return oldCnpj === cnpj && (sameAddress || sameName);
    });
    const { data: existing } = await admin.from("discovery_candidates").select("id,raw_claims")
      .eq("source_id", sourceId).eq("external_key", externalKey).maybeSingle();
    const targetId = existingCandidate?.id ?? existing?.id;
    if (targetId) {
      const previous = existingCandidate?.raw_claims ?? existing?.raw_claims ?? {};
      const update: any = {
        raw_claims: { ...previous, municipal_gazette_latest: rawClaims },
        last_seen_at: new Date().toISOString(),
      };
      if (!existingCandidate?.claimed_address && address) update.claimed_address = address;
      if (!existingCandidate?.proposed_developer && company) update.proposed_developer = company;
      if (!existingCandidate?.claimed_stage) update.claimed_stage = stage;
      await admin.from("discovery_candidates").update(update).eq("id", targetId);
      const evidenceField = "municipal_gazette_discovery:" + documentHash.slice(0,24);
      const { data: oldEvidence } = await admin.from("evidence_records").select("id")
        .eq("candidate_id", targetId).eq("source_id", sourceId).eq("field_name", evidenceField).eq("is_current", true).maybeSingle();
      if (oldEvidence) await admin.from("evidence_records").update({ is_current: false }).eq("id", oldEvidence.id);
      await admin.from("evidence_records").insert({
        source_id: sourceId, candidate_id: targetId, field_name: evidenceField,
        field_value: rawClaims, source_url: pdfUrl, observed_at: new Date().toISOString(),
        confidence: 95, is_current: true,
      });
      updated++;
    } else {
      const { data: created, error } = await admin.from("discovery_candidates").insert({
        municipality_id: municipalityId, source_id: sourceId, external_key: externalKey,
        candidate_name: projectName, proposed_developer: company, claimed_stage: stage,
        claimed_address: address, source_url: pdfUrl, review_status: "needs_validation",
        confidence: 94, raw_claims: rawClaims,
      }).select("id").single();
      if (!error && created) {
        inserted++;
        names.push(projectName);
        existingCandidates.push({ id: created.id, candidate_name: projectName, claimed_address: address, proposed_developer: company, raw_claims: rawClaims });
      }
    }
  }
  return { inserted, updated, names };
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return new Response(JSON.stringify({ ok: false, error: "Method not allowed" }), { status: 405, headers: cors });
  let runId: string | null = null;
  let sourceId: string | null = null;
  try {
    const body = await req.json().catch(() => ({}));
    const force = body?.force === true;
    const limit = Math.max(1, Math.min(MAX_DOCUMENTS, Number(body?.limit) || MAX_DOCUMENTS));
    const now = new Date().toISOString();
    const { data: source, error: sourceError } = await admin.from("data_sources")
      .select("id,name,base_url,last_success_at,last_attempt_at,enabled")
      .eq("name", SOURCE_NAME).single();
    if (sourceError || !source) throw sourceError ?? new Error("Semanário Oficial source missing");
    sourceId = source.id;
    if (!source.enabled) throw new Error("Semanário Oficial source disabled");
    if (!force && source.last_success_at && Date.now() - new Date(source.last_success_at).getTime() < 6 * 24 * 3600000) {
      return new Response(JSON.stringify({ ok: true, skipped: "weekly cooldown" }), { headers: cors });
    }
    if (!force && source.last_attempt_at && Date.now() - new Date(source.last_attempt_at).getTime() < 12 * 3600000) {
      return new Response(JSON.stringify({ ok: true, skipped: "attempt cooldown" }), { headers: cors });
    }
    const cutoff = new Date(Date.now() - 12 * 3600000).toISOString();
    const { data: claimed, error: claimError } = await admin.from("data_sources").update({ last_attempt_at: now })
      .eq("id", source.id).or("last_attempt_at.is.null,last_attempt_at.lt." + cutoff).select("id").maybeSingle();
    if (claimError) throw claimError;
    if (!claimed && !force) return new Response(JSON.stringify({ ok: true, skipped: "another run claimed source" }), { headers: cors });
    const { data: run, error: runError } = await admin.from("collection_runs")
      .insert({ source_id: source.id, status: "running", started_at: now }).select("id").single();
    if (runError) throw runError;
    runId = run.id;
    await admin.from("collection_schedules").update({ last_started_at: now, last_status: "running", updated_at: now })
      .eq("name", "weekly_campina_gazette_refresh");

    const indexUrl = source.base_url || INDEX_URL;
    const apiUrl = new URL("/wp-json/wp/v2/posts", new URL(indexUrl).origin);
    apiUrl.searchParams.set("search", "semanario");
    apiUrl.searchParams.set("per_page", String(limit));
    apiUrl.searchParams.set("orderby", "date");
    apiUrl.searchParams.set("order", "desc");
    apiUrl.searchParams.set("_fields", "id,date,link,title,content");
    let articles: { url: string; text: string }[] = [];
    let apiFailure: string | null = null;
    try {
      const apiResponse = await fetch(apiUrl.toString(), {
        headers: { "User-Agent": "RadarImobiliarioPB/1.0 (municipal public records)", "Accept": "application/json" },
        signal: AbortSignal.timeout(18000),
      });
      if (!apiResponse.ok) throw new Error("WordPress REST API HTTP " + apiResponse.status);
      const posts = await apiResponse.json();
      articles = (Array.isArray(posts) ? posts : [])
        .filter((post: any) => /semanario oficial|separata do semanario oficial/i.test(normalize((post.title?.rendered ?? "") + " " + (post.link ?? ""))))
        .map((post: any) => ({ url: post.link, text: cleanHtml(post.title?.rendered ?? "Semanário Oficial") }))
        .filter((post: any) => !!post.url);
    } catch (apiError) {
      apiFailure = apiError instanceof Error ? apiError.message : String(apiError);
    }
    if (!articles.length) {
      const indexHtml = await fetchText(indexUrl);
      const indexLinks = anchors(indexHtml, indexUrl)
        .filter((a) => /semanario oficial|separata do semanario oficial/.test(normalize(a.text + " " + a.url)))
        .filter((a) => !a.url.includes("/category/"));
      articles = [...new Map(indexLinks.map((a) => [a.url, a])).values()];
    }
    articles = articles.slice(0, limit);
    if (!articles.length) throw new Error("No Semanário Oficial edition posts found via WordPress REST API or index page. API: " + (apiFailure ?? "no matching posts"));

    const { data: municipality, error: municipalityError } = await admin.from("municipalities")
      .select("id").eq("ibge_code", "2504009").single();
    if (municipalityError || !municipality) throw municipalityError ?? new Error("Campina Grande municipality missing");
    const { data: candidates, error: candidateError } = await admin.from("discovery_candidates")
      .select("id,candidate_name,claimed_address,proposed_developer,raw_claims").eq("municipality_id", municipality.id)
      .neq("review_status", "rejected").limit(1000);
    if (candidateError) throw candidateError;
    const candidateIndex = (candidates ?? []).map((c: any) => ({ ...c, normalized: normalize(c.candidate_name) }))
      .filter((c: any) => c.normalized.length >= 8);

    const results: any[] = [];
    const failures: any[] = [];
    let inserted = 0, updated = 0, candidateMatches = 0, candidateDiscoveries = 0, candidateDiscoveryUpdates = 0;
    for (const article of articles) {
      try {
        const articleHtml = await fetchText(article.url);
        const articleAnchors = anchors(articleHtml, article.url);
        const pdfLink = articleAnchors.find((a) => /\.pdf(?:[?#]|$)/i.test(a.url)) ??
          articleAnchors.find((a) => /baixar|download/i.test(a.text));
        if (!pdfLink) throw new Error("No PDF link found on article " + article.url);
        const pdf = await parsePdf(pdfLink.url);
        const normalizedText = normalize(pdf.text);
        const foundTerms = KEYWORDS.filter((term) => normalizedText.includes(normalize(term)));
        const snippets = extractSnippets(pdf.text, foundTerms);
        const discovered = await discoverGazetteCandidates(pdf.text, municipality.id, source.id, article.text, pdfLink.url, pdf.hash, candidateIndex);
        candidateDiscoveries += discovered.inserted;
        candidateDiscoveryUpdates += discovered.updated;
        const matches = candidateIndex.filter((c: any) => normalizedText.includes(c.normalized))
          .map((c: any) => ({ id: c.id, name: c.candidate_name }));
        const published = cleanHtml((articleHtml.match(/Publicado em[^<]{0,100}/i) ?? [])[0] ?? "");
        const payload = {
          document_title: article.text,
          article_url: article.url,
          pdf_url: pdfLink.url,
          published_label: published,
          page_count: pdf.pageCount,
          pages_extracted: Math.min(pdf.pageCount, MAX_PAGES_PER_PDF),
          bytes: pdf.bytes,
          document_sha256: pdf.hash,
          keywords_found: foundTerms,
          relevant_snippets: snippets,
          matched_candidate_names: matches.map((m: any) => m.name),
          candidate_match_count: matches.length,
          is_relevant_to_real_estate: foundTerms.length > 0 || matches.length > 0,
          observed_at: new Date().toISOString(),
          text_excerpt: pdf.text.slice(0, 18000),
        };
        const externalId = "gazette-pdf:" + await sha256(pdfLink.url).then((x) => x.slice(0, 32));
        const payloadHash = await sha256(JSON.stringify({ ...payload, observed_at: undefined }));
        const { data: existing } = await admin.from("source_records").select("id,payload_hash")
          .eq("source_id", source.id).eq("external_id", externalId).maybeSingle();
        if (existing) {
          const patch: Record<string, unknown> = {
            entity_type: "municipal_gazette_document", source_url: pdfLink.url,
            payload, payload_hash: payloadHash, last_seen_at: new Date().toISOString(),
          };
          if (existing.payload_hash !== payloadHash) patch.last_changed_at = new Date().toISOString();
          await admin.from("source_records").update(patch).eq("id", existing.id);
          updated++;
        } else {
          await admin.from("source_records").insert({
            source_id: source.id, external_id: externalId, entity_type: "municipal_gazette_document",
            source_url: pdfLink.url, payload, payload_hash: payloadHash,
            first_seen_at: new Date().toISOString(), last_seen_at: new Date().toISOString(), last_changed_at: new Date().toISOString(),
          });
          inserted++;
        }
        for (const match of matches) {
          const candidate = candidateIndex.find((c: any) => c.id === match.id);
          const fieldName = "municipal_gazette:" + externalId;
          const { data: oldEvidence } = await admin.from("evidence_records").select("id,field_value")
            .eq("candidate_id", match.id).eq("source_id", source.id).eq("field_name", fieldName).eq("is_current", true).maybeSingle();
          if (!oldEvidence || JSON.stringify(oldEvidence.field_value) !== JSON.stringify({ document_title: article.text, pdf_url: pdfLink.url, document_sha256: pdf.hash, relevant_snippets: snippets })) {
            await admin.from("evidence_records").update({ is_current: false }).eq("candidate_id", match.id)
              .eq("source_id", source.id).eq("field_name", fieldName).eq("is_current", true);
            await admin.from("evidence_records").insert({
              source_id: source.id, candidate_id: match.id, field_name: fieldName,
              field_value: { document_title: article.text, pdf_url: pdfLink.url, document_sha256: pdf.hash, relevant_snippets: snippets },
              source_url: pdfLink.url, observed_at: new Date().toISOString(), confidence: 95, is_current: true,
            });
            candidateMatches++;
            await admin.from("discovery_candidates").update({
              raw_claims: { ...(candidate?.raw_claims ?? {}), municipal_gazette_latest: { document_title: article.text, pdf_url: pdfLink.url, document_sha256: pdf.hash, observed_at: new Date().toISOString() } },
            }).eq("id", match.id);
          }
        }
        results.push({ title: article.text, pdf_url: pdfLink.url, page_count: pdf.pageCount, keywords: foundTerms.length, candidate_matches: matches.length, relevant: payload.is_relevant_to_real_estate });
      } catch (error) {
        failures.push({ article: article.url, error: error instanceof Error ? error.message : String(error) });
      }
    }
    const finishedAt = new Date().toISOString();
    const status = failures.length ? "failed" : "success";
    await admin.from("collection_runs").update({
      status, finished_at: finishedAt, records_seen: results.length + failures.length,
      records_inserted: inserted, records_updated: updated, records_rejected: failures.length,
      error_summary: failures.length ? JSON.stringify(failures.slice(0, 12)) : null,
      metrics: { articles_found: articles.length, documents_processed: results.length, failures, candidate_matches: candidateMatches, candidate_discoveries: candidateDiscoveries, candidate_discovery_updates: candidateDiscoveryUpdates, results },
    }).eq("id", runId);
    await admin.from("collection_schedules").update({ last_finished_at: finishedAt, last_status: status, updated_at: finishedAt })
      .eq("name", "weekly_campina_gazette_refresh");
    if (!failures.length) await admin.from("data_sources").update({ last_success_at: finishedAt, last_attempt_at: finishedAt }).eq("id", source.id);
    return new Response(JSON.stringify({ ok: !failures.length, articles_found: articles.length, processed: results.length, failures, inserted, updated, candidate_matches: candidateMatches, candidate_discoveries: candidateDiscoveries, candidate_discovery_updates: candidateDiscoveryUpdates, results }), {
      status: failures.length ? 207 : 200, headers: cors,
    });
  } catch (error) {
    const message = error instanceof Error ? (error.stack ?? error.message) : String(error);
    const finishedAt = new Date().toISOString();
    if (runId) await admin.from("collection_runs").update({ status: "failed", finished_at: finishedAt, error_summary: message }).eq("id", runId);
    if (sourceId) await admin.from("data_sources").update({ last_attempt_at: finishedAt }).eq("id", sourceId);
    await admin.from("collection_schedules").update({ last_finished_at: finishedAt, last_status: "failed", updated_at: finishedAt })
      .eq("name", "weekly_campina_gazette_refresh");
    return new Response(JSON.stringify({ ok: false, error: message }), { status: 502, headers: cors });
  }
});
