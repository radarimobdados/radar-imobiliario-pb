import type { SupabaseClient } from "@supabase/supabase-js";
import type { Database } from "../types/supabase";

type RadarClient = SupabaseClient<Database>;

export async function getCitySummary(client: RadarClient) {
  const { data, error } = await client
    .from("app_radar_city_summary")
    .select("*")
    .order("municipality_name");
  if (error) throw error;
  return data;
}

export async function getPublicDevelopments(client: RadarClient, municipality?: string) {
  let query = client
    .from("app_published_developments")
    .select("*")
    .order("municipality_name")
    .order("name");
  if (municipality) query = query.eq("municipality_name", municipality);
  const { data, error } = await query;
  if (error) throw error;
  return data;
}

export async function getMarketIndicators(
  client: RadarClient,
  options: { municipality?: string; indicatorCode?: string; limit?: number } = {},
) {
  let query = client
    .from("app_radar_market_indicators")
    .select("*")
    .order("observed_date", { ascending: false })
    .limit(options.limit ?? 250);
  if (options.municipality) query = query.eq("municipality_name", options.municipality);
  if (options.indicatorCode) query = query.eq("indicator_code", options.indicatorCode);
  const { data, error } = await query;
  if (error) throw error;
  return data;
}

// Staff/admin only: RLS on discovery_candidates and raw_records applies.
export async function getCandidates(
  client: RadarClient,
  options: { municipality?: string; status?: string; limit?: number } = {},
) {
  let query = client
    .from("app_radar_candidates")
    .select("*")
    .order("created_at", { ascending: false })
    .limit(options.limit ?? 100);
  if (options.municipality) query = query.eq("municipality_name", options.municipality);
  if (options.status) query = query.eq("review_status", options.status);
  const { data, error } = await query;
  if (error) throw error;
  return data;
}

// Staff/admin only: source coverage and raw evidence are not public catalog data.
export async function getSourceCoverage(client: RadarClient, municipality?: string) {
  let query = client
    .from("app_radar_source_coverage")
    .select("*")
    .order("municipality_name")
    .order("source_name");
  if (municipality) query = query.eq("municipality_name", municipality);
  const { data, error } = await query;
  if (error) throw error;
  return data;
}

export async function getCollectorHealth(client: RadarClient) {
  const { data, error } = await client
    .from("app_radar_collector_health")
    .select("*")
    .order("source_name")
    .order("endpoint_code");
  if (error) throw error;
  return data;
}
