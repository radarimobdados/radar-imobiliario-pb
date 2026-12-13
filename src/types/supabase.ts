export type Json =
  | string
  | number
  | boolean
  | null
  | { [key: string]: Json | undefined }
  | Json[]

export type Database = {
  // Allows to automatically instantiate createClient with right options
  // instead of createClient<Database, { PostgrestVersion: 'XX' }>(URL, KEY)
  __InternalSupabase: {
    PostgrestVersion: "17.1"
  }
  public: {
    Tables: {
      audit_events: {
        Row: {
          action: string
          actor_user_id: string | null
          after_data: Json | null
          before_data: Json | null
          created_at: string
          entity_id: string | null
          entity_type: string | null
          id: string
          metadata: NonNullable<Json>
        }
        ComputedFields: never
        Insert: {
          action: string
          actor_user_id?: string | null
          after_data?: Json | null
          before_data?: Json | null
          created_at?: string
          entity_id?: string | null
          entity_type?: string | null
          id?: string
          metadata?: NonNullable<Json>
        }
        Update: {
          action?: string
          actor_user_id?: string | null
          after_data?: Json | null
          before_data?: Json | null
          created_at?: string
          entity_id?: string | null
          entity_type?: string | null
          id?: string
          metadata?: NonNullable<Json>
        }
        Relationships: []
      }
      collection_runs: {
        Row: {
          created_at: string
          endpoint_id: string | null
          error_message: string | null
          finished_at: string | null
          id: string
          metadata: NonNullable<Json>
          records_changed: number
          records_new: number
          records_rejected: number
          records_seen: number
          source_id: string | null
          started_at: string | null
          status: string
          trigger_type: string
        }
        ComputedFields: never
        Insert: {
          created_at?: string
          endpoint_id?: string | null
          error_message?: string | null
          finished_at?: string | null
          id?: string
          metadata?: NonNullable<Json>
          records_changed?: number
          records_new?: number
          records_rejected?: number
          records_seen?: number
          source_id?: string | null
          started_at?: string | null
          status?: string
          trigger_type?: string
        }
        Update: {
          created_at?: string
          endpoint_id?: string | null
          error_message?: string | null
          finished_at?: string | null
          id?: string
          metadata?: NonNullable<Json>
          records_changed?: number
          records_new?: number
          records_rejected?: number
          records_seen?: number
          source_id?: string | null
          started_at?: string | null
          status?: string
          trigger_type?: string
        }
        Relationships: [
          {
            foreignKeyName: "collection_runs_endpoint_id_fkey"
            columns: ["endpoint_id"]
            isOneToOne: false
            referencedRelation: "app_radar_collector_health"
            referencedColumns: ["endpoint_id"]
          },
          {
            foreignKeyName: "collection_runs_endpoint_id_fkey"
            columns: ["endpoint_id"]
            isOneToOne: false
            referencedRelation: "source_endpoints"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "collection_runs_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_candidates"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "collection_runs_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_collector_health"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "collection_runs_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_source_coverage"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "collection_runs_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_source_monitoring"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "collection_runs_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "sources"
            referencedColumns: ["id"]
          },
        ]
      }
      companies: {
        Row: {
          address: NonNullable<Json>
          cnpj: string | null
          cnpj_root: string | null
          company_roles: string[]
          company_status: string | null
          created_at: string
          creci_registration: string | null
          data_quality_score: number | null
          discovery_status: string
          email: string | null
          id: string
          last_verified_at: string | null
          legal_name: string
          legal_nature: string | null
          municipality_id: string | null
          notes: string | null
          opening_date: string | null
          phone: string | null
          primary_cnae: string | null
          registration_source: string | null
          secondary_cnaes: NonNullable<Json>
          trade_name: string | null
          updated_at: string
          website: string | null
        }
        ComputedFields: never
        Insert: {
          address?: NonNullable<Json>
          cnpj?: string | null
          cnpj_root?: string | null
          company_roles?: string[]
          company_status?: string | null
          created_at?: string
          creci_registration?: string | null
          data_quality_score?: number | null
          discovery_status?: string
          email?: string | null
          id?: string
          last_verified_at?: string | null
          legal_name: string
          legal_nature?: string | null
          municipality_id?: string | null
          notes?: string | null
          opening_date?: string | null
          phone?: string | null
          primary_cnae?: string | null
          registration_source?: string | null
          secondary_cnaes?: NonNullable<Json>
          trade_name?: string | null
          updated_at?: string
          website?: string | null
        }
        Update: {
          address?: NonNullable<Json>
          cnpj?: string | null
          cnpj_root?: string | null
          company_roles?: string[]
          company_status?: string | null
          created_at?: string
          creci_registration?: string | null
          data_quality_score?: number | null
          discovery_status?: string
          email?: string | null
          id?: string
          last_verified_at?: string | null
          legal_name?: string
          legal_nature?: string | null
          municipality_id?: string | null
          notes?: string | null
          opening_date?: string | null
          phone?: string | null
          primary_cnae?: string | null
          registration_source?: string | null
          secondary_cnaes?: NonNullable<Json>
          trade_name?: string | null
          updated_at?: string
          website?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "companies_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_municipality_market_summary"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "companies_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_radar_candidates"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "companies_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_radar_city_summary"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "companies_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_radar_market_indicators"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "companies_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_radar_source_coverage"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "companies_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_source_coverage_summary"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "companies_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "municipalities"
            referencedColumns: ["id"]
          },
        ]
      }
      company_cnaes: {
        Row: {
          cnae_code: string
          company_id: string
          description: string | null
          id: string
          is_primary: boolean
          observed_at: string
          source_id: string | null
        }
        ComputedFields: never
        Insert: {
          cnae_code: string
          company_id: string
          description?: string | null
          id?: string
          is_primary?: boolean
          observed_at?: string
          source_id?: string | null
        }
        Update: {
          cnae_code?: string
          company_id?: string
          description?: string | null
          id?: string
          is_primary?: boolean
          observed_at?: string
          source_id?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "company_cnaes_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "company_cnaes_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_candidates"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "company_cnaes_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_collector_health"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "company_cnaes_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_source_coverage"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "company_cnaes_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_source_monitoring"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "company_cnaes_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "sources"
            referencedColumns: ["id"]
          },
        ]
      }
      company_relationships: {
        Row: {
          company_id: string
          created_at: string
          evidence_id: string | null
          id: string
          related_company_id: string
          relationship_type: string
          valid_from: string | null
          valid_until: string | null
        }
        ComputedFields: never
        Insert: {
          company_id: string
          created_at?: string
          evidence_id?: string | null
          id?: string
          related_company_id: string
          relationship_type: string
          valid_from?: string | null
          valid_until?: string | null
        }
        Update: {
          company_id?: string
          created_at?: string
          evidence_id?: string | null
          id?: string
          related_company_id?: string
          relationship_type?: string
          valid_from?: string | null
          valid_until?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "company_relationships_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "company_relationships_evidence_id_fkey"
            columns: ["evidence_id"]
            isOneToOne: false
            referencedRelation: "evidence"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "company_relationships_related_company_id_fkey"
            columns: ["related_company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
        ]
      }
      company_source_records: {
        Row: {
          company_id: string
          evidence_note: string | null
          id: string
          observed_at: string
          raw_record_id: string | null
          source_id: string | null
          source_url: string | null
        }
        ComputedFields: never
        Insert: {
          company_id: string
          evidence_note?: string | null
          id?: string
          observed_at?: string
          raw_record_id?: string | null
          source_id?: string | null
          source_url?: string | null
        }
        Update: {
          company_id?: string
          evidence_note?: string | null
          id?: string
          observed_at?: string
          raw_record_id?: string | null
          source_id?: string | null
          source_url?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "company_source_records_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "company_source_records_raw_record_id_fkey"
            columns: ["raw_record_id"]
            isOneToOne: false
            referencedRelation: "app_radar_candidates"
            referencedColumns: ["raw_record_id"]
          },
          {
            foreignKeyName: "company_source_records_raw_record_id_fkey"
            columns: ["raw_record_id"]
            isOneToOne: false
            referencedRelation: "raw_records"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "company_source_records_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_candidates"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "company_source_records_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_collector_health"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "company_source_records_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_source_coverage"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "company_source_records_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_source_monitoring"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "company_source_records_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "sources"
            referencedColumns: ["id"]
          },
        ]
      }
      connector_events: {
        Row: {
          collection_run_id: string | null
          connector_id: string
          created_at: string
          details: NonNullable<Json>
          event_code: string | null
          event_level: string
          id: string
          message: string
        }
        ComputedFields: never
        Insert: {
          collection_run_id?: string | null
          connector_id: string
          created_at?: string
          details?: NonNullable<Json>
          event_code?: string | null
          event_level?: string
          id?: string
          message: string
        }
        Update: {
          collection_run_id?: string | null
          connector_id?: string
          created_at?: string
          details?: NonNullable<Json>
          event_code?: string | null
          event_level?: string
          id?: string
          message?: string
        }
        Relationships: [
          {
            foreignKeyName: "connector_events_collection_run_id_fkey"
            columns: ["collection_run_id"]
            isOneToOne: false
            referencedRelation: "collection_runs"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "connector_events_connector_id_fkey"
            columns: ["connector_id"]
            isOneToOne: false
            referencedRelation: "connector_registry"
            referencedColumns: ["id"]
          },
        ]
      }
      connector_registry: {
        Row: {
          auth_method: string | null
          code: string
          configuration: NonNullable<Json>
          connector_type: string
          created_at: string
          id: string
          implementation_key: string
          last_error: string | null
          last_error_at: string | null
          last_success_at: string | null
          name: string
          permission_reviewed_at: string | null
          schedule_cron: string | null
          secret_reference: string | null
          source_id: string | null
          status: string
          terms_reviewed_at: string | null
          updated_at: string
        }
        ComputedFields: never
        Insert: {
          auth_method?: string | null
          code: string
          configuration?: NonNullable<Json>
          connector_type: string
          created_at?: string
          id?: string
          implementation_key: string
          last_error?: string | null
          last_error_at?: string | null
          last_success_at?: string | null
          name: string
          permission_reviewed_at?: string | null
          schedule_cron?: string | null
          secret_reference?: string | null
          source_id?: string | null
          status?: string
          terms_reviewed_at?: string | null
          updated_at?: string
        }
        Update: {
          auth_method?: string | null
          code?: string
          configuration?: NonNullable<Json>
          connector_type?: string
          created_at?: string
          id?: string
          implementation_key?: string
          last_error?: string | null
          last_error_at?: string | null
          last_success_at?: string | null
          name?: string
          permission_reviewed_at?: string | null
          schedule_cron?: string | null
          secret_reference?: string | null
          source_id?: string | null
          status?: string
          terms_reviewed_at?: string | null
          updated_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "connector_registry_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_candidates"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "connector_registry_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_collector_health"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "connector_registry_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_source_coverage"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "connector_registry_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_source_monitoring"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "connector_registry_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "sources"
            referencedColumns: ["id"]
          },
        ]
      }
      construction_progress: {
        Row: {
          created_at: string
          development_id: string
          id: string
          notes: string | null
          progress_percent: number | null
          reported_at: string | null
          source_id: string | null
          source_url: string | null
          stage: string | null
        }
        ComputedFields: never
        Insert: {
          created_at?: string
          development_id: string
          id?: string
          notes?: string | null
          progress_percent?: number | null
          reported_at?: string | null
          source_id?: string | null
          source_url?: string | null
          stage?: string | null
        }
        Update: {
          created_at?: string
          development_id?: string
          id?: string
          notes?: string | null
          progress_percent?: number | null
          reported_at?: string | null
          source_id?: string | null
          source_url?: string | null
          stage?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "construction_progress_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "app_development_data_quality"
            referencedColumns: ["development_id"]
          },
          {
            foreignKeyName: "construction_progress_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "app_published_developments"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "construction_progress_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "app_radar_developments"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "construction_progress_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "developments"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "construction_progress_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_candidates"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "construction_progress_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_collector_health"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "construction_progress_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_source_coverage"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "construction_progress_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_source_monitoring"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "construction_progress_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "sources"
            referencedColumns: ["id"]
          },
        ]
      }
      development_approval_events: {
        Row: {
          actor_user_id: string | null
          approval_id: string
          created_at: string
          event_type: string
          id: string
          new_status: string | null
          notes: string | null
          payload: NonNullable<Json>
          previous_status: string | null
        }
        ComputedFields: never
        Insert: {
          actor_user_id?: string | null
          approval_id: string
          created_at?: string
          event_type: string
          id?: string
          new_status?: string | null
          notes?: string | null
          payload?: NonNullable<Json>
          previous_status?: string | null
        }
        Update: {
          actor_user_id?: string | null
          approval_id?: string
          created_at?: string
          event_type?: string
          id?: string
          new_status?: string | null
          notes?: string | null
          payload?: NonNullable<Json>
          previous_status?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "development_approval_events_approval_id_fkey"
            columns: ["approval_id"]
            isOneToOne: false
            referencedRelation: "development_approvals"
            referencedColumns: ["id"]
          },
        ]
      }
      development_approvals: {
        Row: {
          application_date: string | null
          approval_type: string
          created_at: string
          created_by: string | null
          decision_date: string | null
          development_id: string
          document_number: string | null
          document_storage_path: string | null
          evidence_id: string | null
          expiration_date: string | null
          id: string
          issuer: string | null
          metadata: NonNullable<Json>
          notes: string | null
          protocol_number: string | null
          source_id: string | null
          source_url: string | null
          status: string
          updated_at: string
        }
        ComputedFields: never
        Insert: {
          application_date?: string | null
          approval_type: string
          created_at?: string
          created_by?: string | null
          decision_date?: string | null
          development_id: string
          document_number?: string | null
          document_storage_path?: string | null
          evidence_id?: string | null
          expiration_date?: string | null
          id?: string
          issuer?: string | null
          metadata?: NonNullable<Json>
          notes?: string | null
          protocol_number?: string | null
          source_id?: string | null
          source_url?: string | null
          status?: string
          updated_at?: string
        }
        Update: {
          application_date?: string | null
          approval_type?: string
          created_at?: string
          created_by?: string | null
          decision_date?: string | null
          development_id?: string
          document_number?: string | null
          document_storage_path?: string | null
          evidence_id?: string | null
          expiration_date?: string | null
          id?: string
          issuer?: string | null
          metadata?: NonNullable<Json>
          notes?: string | null
          protocol_number?: string | null
          source_id?: string | null
          source_url?: string | null
          status?: string
          updated_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "development_approvals_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "app_development_data_quality"
            referencedColumns: ["development_id"]
          },
          {
            foreignKeyName: "development_approvals_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "app_published_developments"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "development_approvals_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "app_radar_developments"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "development_approvals_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "developments"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "development_approvals_evidence_id_fkey"
            columns: ["evidence_id"]
            isOneToOne: false
            referencedRelation: "evidence"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "development_approvals_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_candidates"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "development_approvals_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_collector_health"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "development_approvals_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_source_coverage"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "development_approvals_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_source_monitoring"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "development_approvals_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "sources"
            referencedColumns: ["id"]
          },
        ]
      }
      development_companies: {
        Row: {
          company_id: string
          development_id: string
          evidence_note: string | null
          id: string
          is_primary: boolean
          relationship_type: string
          valid_from: string | null
          valid_until: string | null
        }
        ComputedFields: never
        Insert: {
          company_id: string
          development_id: string
          evidence_note?: string | null
          id?: string
          is_primary?: boolean
          relationship_type: string
          valid_from?: string | null
          valid_until?: string | null
        }
        Update: {
          company_id?: string
          development_id?: string
          evidence_note?: string | null
          id?: string
          is_primary?: boolean
          relationship_type?: string
          valid_from?: string | null
          valid_until?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "development_companies_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "development_companies_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "app_development_data_quality"
            referencedColumns: ["development_id"]
          },
          {
            foreignKeyName: "development_companies_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "app_published_developments"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "development_companies_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "app_radar_developments"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "development_companies_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "developments"
            referencedColumns: ["id"]
          },
        ]
      }
      development_documents: {
        Row: {
          access_level: string
          captured_at: string
          checksum: string | null
          development_id: string
          document_type: string
          file_size_bytes: number | null
          id: string
          metadata: NonNullable<Json>
          mime_type: string | null
          original_url: string | null
          source_id: string | null
          storage_path: string | null
          title: string
        }
        ComputedFields: never
        Insert: {
          access_level?: string
          captured_at?: string
          checksum?: string | null
          development_id: string
          document_type: string
          file_size_bytes?: number | null
          id?: string
          metadata?: NonNullable<Json>
          mime_type?: string | null
          original_url?: string | null
          source_id?: string | null
          storage_path?: string | null
          title: string
        }
        Update: {
          access_level?: string
          captured_at?: string
          checksum?: string | null
          development_id?: string
          document_type?: string
          file_size_bytes?: number | null
          id?: string
          metadata?: NonNullable<Json>
          mime_type?: string | null
          original_url?: string | null
          source_id?: string | null
          storage_path?: string | null
          title?: string
        }
        Relationships: [
          {
            foreignKeyName: "development_documents_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "app_development_data_quality"
            referencedColumns: ["development_id"]
          },
          {
            foreignKeyName: "development_documents_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "app_published_developments"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "development_documents_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "app_radar_developments"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "development_documents_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "developments"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "development_documents_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_candidates"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "development_documents_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_collector_health"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "development_documents_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_source_coverage"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "development_documents_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_source_monitoring"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "development_documents_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "sources"
            referencedColumns: ["id"]
          },
        ]
      }
      development_features: {
        Row: {
          development_id: string
          feature_category: string
          feature_name: string
          feature_value: Json | null
          id: string
          observed_at: string
          source_id: string | null
        }
        ComputedFields: never
        Insert: {
          development_id: string
          feature_category: string
          feature_name: string
          feature_value?: Json | null
          id?: string
          observed_at?: string
          source_id?: string | null
        }
        Update: {
          development_id?: string
          feature_category?: string
          feature_name?: string
          feature_value?: Json | null
          id?: string
          observed_at?: string
          source_id?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "development_features_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "app_development_data_quality"
            referencedColumns: ["development_id"]
          },
          {
            foreignKeyName: "development_features_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "app_published_developments"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "development_features_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "app_radar_developments"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "development_features_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "developments"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "development_features_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_candidates"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "development_features_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_collector_health"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "development_features_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_source_coverage"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "development_features_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_source_monitoring"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "development_features_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "sources"
            referencedColumns: ["id"]
          },
        ]
      }
      development_inventory_snapshots: {
        Row: {
          captured_at: string
          captured_by: string | null
          confidence: string
          development_id: string
          evidence_id: string | null
          id: string
          metadata: NonNullable<Json>
          notes: string | null
          snapshot_date: string
          source_id: string | null
          source_url: string | null
          total_units: number | null
          units_available: number | null
          units_released: number | null
          units_reserved: number | null
          units_sold: number | null
          units_unreleased: number | null
        }
        ComputedFields: never
        Insert: {
          captured_at?: string
          captured_by?: string | null
          confidence?: string
          development_id: string
          evidence_id?: string | null
          id?: string
          metadata?: NonNullable<Json>
          notes?: string | null
          snapshot_date: string
          source_id?: string | null
          source_url?: string | null
          total_units?: number | null
          units_available?: number | null
          units_released?: number | null
          units_reserved?: number | null
          units_sold?: number | null
          units_unreleased?: number | null
        }
        Update: {
          captured_at?: string
          captured_by?: string | null
          confidence?: string
          development_id?: string
          evidence_id?: string | null
          id?: string
          metadata?: NonNullable<Json>
          notes?: string | null
          snapshot_date?: string
          source_id?: string | null
          source_url?: string | null
          total_units?: number | null
          units_available?: number | null
          units_released?: number | null
          units_reserved?: number | null
          units_sold?: number | null
          units_unreleased?: number | null
        }
        Relationships: [
          {
            foreignKeyName: "development_inventory_snapshots_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "app_development_data_quality"
            referencedColumns: ["development_id"]
          },
          {
            foreignKeyName: "development_inventory_snapshots_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "app_published_developments"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "development_inventory_snapshots_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "app_radar_developments"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "development_inventory_snapshots_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "developments"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "development_inventory_snapshots_evidence_id_fkey"
            columns: ["evidence_id"]
            isOneToOne: false
            referencedRelation: "evidence"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "development_inventory_snapshots_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_candidates"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "development_inventory_snapshots_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_collector_health"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "development_inventory_snapshots_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_source_coverage"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "development_inventory_snapshots_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_source_monitoring"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "development_inventory_snapshots_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "sources"
            referencedColumns: ["id"]
          },
        ]
      }
      development_land_parcels: {
        Row: {
          block_identifier: string | null
          boundary_geojson: Json | null
          cadastral_registration: string | null
          created_at: string
          development_id: string
          evidence_id: string | null
          frontage_m: number | null
          id: string
          land_use: string | null
          legal_status: string | null
          lot_identifier: string | null
          metadata: NonNullable<Json>
          municipality_id: string | null
          notes: string | null
          parcel_area_m2: number | null
          property_registry_office: string | null
          registry_book: string | null
          registry_number: string | null
          registry_page: string | null
          source_id: string | null
          source_url: string | null
          updated_at: string
          zoning_code: string | null
        }
        ComputedFields: never
        Insert: {
          block_identifier?: string | null
          boundary_geojson?: Json | null
          cadastral_registration?: string | null
          created_at?: string
          development_id: string
          evidence_id?: string | null
          frontage_m?: number | null
          id?: string
          land_use?: string | null
          legal_status?: string | null
          lot_identifier?: string | null
          metadata?: NonNullable<Json>
          municipality_id?: string | null
          notes?: string | null
          parcel_area_m2?: number | null
          property_registry_office?: string | null
          registry_book?: string | null
          registry_number?: string | null
          registry_page?: string | null
          source_id?: string | null
          source_url?: string | null
          updated_at?: string
          zoning_code?: string | null
        }
        Update: {
          block_identifier?: string | null
          boundary_geojson?: Json | null
          cadastral_registration?: string | null
          created_at?: string
          development_id?: string
          evidence_id?: string | null
          frontage_m?: number | null
          id?: string
          land_use?: string | null
          legal_status?: string | null
          lot_identifier?: string | null
          metadata?: NonNullable<Json>
          municipality_id?: string | null
          notes?: string | null
          parcel_area_m2?: number | null
          property_registry_office?: string | null
          registry_book?: string | null
          registry_number?: string | null
          registry_page?: string | null
          source_id?: string | null
          source_url?: string | null
          updated_at?: string
          zoning_code?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "development_land_parcels_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "app_development_data_quality"
            referencedColumns: ["development_id"]
          },
          {
            foreignKeyName: "development_land_parcels_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "app_published_developments"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "development_land_parcels_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "app_radar_developments"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "development_land_parcels_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "developments"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "development_land_parcels_evidence_id_fkey"
            columns: ["evidence_id"]
            isOneToOne: false
            referencedRelation: "evidence"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "development_land_parcels_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_municipality_market_summary"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "development_land_parcels_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_radar_candidates"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "development_land_parcels_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_radar_city_summary"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "development_land_parcels_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_radar_market_indicators"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "development_land_parcels_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_radar_source_coverage"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "development_land_parcels_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_source_coverage_summary"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "development_land_parcels_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "municipalities"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "development_land_parcels_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_candidates"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "development_land_parcels_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_collector_health"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "development_land_parcels_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_source_coverage"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "development_land_parcels_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_source_monitoring"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "development_land_parcels_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "sources"
            referencedColumns: ["id"]
          },
        ]
      }
      development_media: {
        Row: {
          captured_at: string
          development_id: string
          id: string
          is_public: boolean
          media_type: string
          original_url: string | null
          source_id: string | null
          storage_path: string | null
          title: string | null
        }
        ComputedFields: never
        Insert: {
          captured_at?: string
          development_id: string
          id?: string
          is_public?: boolean
          media_type: string
          original_url?: string | null
          source_id?: string | null
          storage_path?: string | null
          title?: string | null
        }
        Update: {
          captured_at?: string
          development_id?: string
          id?: string
          is_public?: boolean
          media_type?: string
          original_url?: string | null
          source_id?: string | null
          storage_path?: string | null
          title?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "development_media_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "app_development_data_quality"
            referencedColumns: ["development_id"]
          },
          {
            foreignKeyName: "development_media_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "app_published_developments"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "development_media_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "app_radar_developments"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "development_media_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "developments"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "development_media_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_candidates"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "development_media_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_collector_health"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "development_media_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_source_coverage"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "development_media_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_source_monitoring"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "development_media_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "sources"
            referencedColumns: ["id"]
          },
        ]
      }
      development_sources: {
        Row: {
          confidence: string
          development_id: string
          id: string
          notes: string | null
          observed_at: string
          raw_record_id: string | null
          source_id: string | null
          source_title: string | null
          source_url: string | null
        }
        ComputedFields: never
        Insert: {
          confidence?: string
          development_id: string
          id?: string
          notes?: string | null
          observed_at?: string
          raw_record_id?: string | null
          source_id?: string | null
          source_title?: string | null
          source_url?: string | null
        }
        Update: {
          confidence?: string
          development_id?: string
          id?: string
          notes?: string | null
          observed_at?: string
          raw_record_id?: string | null
          source_id?: string | null
          source_title?: string | null
          source_url?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "development_sources_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "app_development_data_quality"
            referencedColumns: ["development_id"]
          },
          {
            foreignKeyName: "development_sources_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "app_published_developments"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "development_sources_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "app_radar_developments"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "development_sources_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "developments"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "development_sources_raw_record_id_fkey"
            columns: ["raw_record_id"]
            isOneToOne: false
            referencedRelation: "app_radar_candidates"
            referencedColumns: ["raw_record_id"]
          },
          {
            foreignKeyName: "development_sources_raw_record_id_fkey"
            columns: ["raw_record_id"]
            isOneToOne: false
            referencedRelation: "raw_records"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "development_sources_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_candidates"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "development_sources_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_collector_health"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "development_sources_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_source_coverage"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "development_sources_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_source_monitoring"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "development_sources_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "sources"
            referencedColumns: ["id"]
          },
        ]
      }
      development_status_history: {
        Row: {
          change_reason: string | null
          changed_at: string
          development_id: string
          evidence_id: string | null
          id: string
          new_construction_status: string | null
          new_sales_status: string
          previous_construction_status: string | null
          previous_sales_status: string | null
          raw_record_id: string | null
          source_id: string | null
        }
        ComputedFields: never
        Insert: {
          change_reason?: string | null
          changed_at?: string
          development_id: string
          evidence_id?: string | null
          id?: string
          new_construction_status?: string | null
          new_sales_status: string
          previous_construction_status?: string | null
          previous_sales_status?: string | null
          raw_record_id?: string | null
          source_id?: string | null
        }
        Update: {
          change_reason?: string | null
          changed_at?: string
          development_id?: string
          evidence_id?: string | null
          id?: string
          new_construction_status?: string | null
          new_sales_status?: string
          previous_construction_status?: string | null
          previous_sales_status?: string | null
          raw_record_id?: string | null
          source_id?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "development_status_history_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "app_development_data_quality"
            referencedColumns: ["development_id"]
          },
          {
            foreignKeyName: "development_status_history_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "app_published_developments"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "development_status_history_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "app_radar_developments"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "development_status_history_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "developments"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "development_status_history_evidence_id_fkey"
            columns: ["evidence_id"]
            isOneToOne: false
            referencedRelation: "evidence"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "development_status_history_raw_record_id_fkey"
            columns: ["raw_record_id"]
            isOneToOne: false
            referencedRelation: "app_radar_candidates"
            referencedColumns: ["raw_record_id"]
          },
          {
            foreignKeyName: "development_status_history_raw_record_id_fkey"
            columns: ["raw_record_id"]
            isOneToOne: false
            referencedRelation: "raw_records"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "development_status_history_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_candidates"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "development_status_history_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_collector_health"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "development_status_history_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_source_coverage"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "development_status_history_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_source_monitoring"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "development_status_history_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "sources"
            referencedColumns: ["id"]
          },
        ]
      }
      developments: {
        Row: {
          actual_delivery_date: string | null
          address_text: string | null
          bathrooms_max: number | null
          bathrooms_min: number | null
          bedrooms_max: number | null
          bedrooms_min: number | null
          building_permit: string | null
          built_area_m2: number | null
          construction_status: string
          created_at: string
          description: string | null
          development_type: string
          expected_delivery_date: string | null
          floors_count: number | null
          habite_se: string | null
          id: string
          incorporation_registration: string | null
          is_new_property: boolean
          is_published: boolean
          land_area_m2: number | null
          latitude: number | null
          launch_date: string | null
          longitude: number | null
          municipality_id: string
          name: string
          neighborhood: string | null
          parking_spaces: number | null
          postal_code: string | null
          private_area_max_m2: number | null
          private_area_min_m2: number | null
          sales_status: string
          slug: string | null
          subtype: string | null
          total_units: number | null
          towers_count: number | null
          updated_at: string
          verification_status: string
        }
        ComputedFields: never
        Insert: {
          actual_delivery_date?: string | null
          address_text?: string | null
          bathrooms_max?: number | null
          bathrooms_min?: number | null
          bedrooms_max?: number | null
          bedrooms_min?: number | null
          building_permit?: string | null
          built_area_m2?: number | null
          construction_status?: string
          created_at?: string
          description?: string | null
          development_type: string
          expected_delivery_date?: string | null
          floors_count?: number | null
          habite_se?: string | null
          id?: string
          incorporation_registration?: string | null
          is_new_property?: boolean
          is_published?: boolean
          land_area_m2?: number | null
          latitude?: number | null
          launch_date?: string | null
          longitude?: number | null
          municipality_id: string
          name: string
          neighborhood?: string | null
          parking_spaces?: number | null
          postal_code?: string | null
          private_area_max_m2?: number | null
          private_area_min_m2?: number | null
          sales_status?: string
          slug?: string | null
          subtype?: string | null
          total_units?: number | null
          towers_count?: number | null
          updated_at?: string
          verification_status?: string
        }
        Update: {
          actual_delivery_date?: string | null
          address_text?: string | null
          bathrooms_max?: number | null
          bathrooms_min?: number | null
          bedrooms_max?: number | null
          bedrooms_min?: number | null
          building_permit?: string | null
          built_area_m2?: number | null
          construction_status?: string
          created_at?: string
          description?: string | null
          development_type?: string
          expected_delivery_date?: string | null
          floors_count?: number | null
          habite_se?: string | null
          id?: string
          incorporation_registration?: string | null
          is_new_property?: boolean
          is_published?: boolean
          land_area_m2?: number | null
          latitude?: number | null
          launch_date?: string | null
          longitude?: number | null
          municipality_id?: string
          name?: string
          neighborhood?: string | null
          parking_spaces?: number | null
          postal_code?: string | null
          private_area_max_m2?: number | null
          private_area_min_m2?: number | null
          sales_status?: string
          slug?: string | null
          subtype?: string | null
          total_units?: number | null
          towers_count?: number | null
          updated_at?: string
          verification_status?: string
        }
        Relationships: [
          {
            foreignKeyName: "developments_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_municipality_market_summary"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "developments_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_radar_candidates"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "developments_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_radar_city_summary"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "developments_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_radar_market_indicators"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "developments_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_radar_source_coverage"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "developments_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_source_coverage_summary"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "developments_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "municipalities"
            referencedColumns: ["id"]
          },
        ]
      }
      discovery_candidates: {
        Row: {
          candidate_name: string | null
          candidate_payload: NonNullable<Json>
          candidate_type: string
          created_at: string
          external_id: string | null
          id: string
          match_score: number | null
          matched_company_id: string | null
          matched_development_id: string | null
          municipality_id: string | null
          raw_record_id: string | null
          review_notes: string | null
          review_status: string
          reviewed_at: string | null
          reviewed_by: string | null
          source_id: string | null
        }
        ComputedFields: never
        Insert: {
          candidate_name?: string | null
          candidate_payload?: NonNullable<Json>
          candidate_type: string
          created_at?: string
          external_id?: string | null
          id?: string
          match_score?: number | null
          matched_company_id?: string | null
          matched_development_id?: string | null
          municipality_id?: string | null
          raw_record_id?: string | null
          review_notes?: string | null
          review_status?: string
          reviewed_at?: string | null
          reviewed_by?: string | null
          source_id?: string | null
        }
        Update: {
          candidate_name?: string | null
          candidate_payload?: NonNullable<Json>
          candidate_type?: string
          created_at?: string
          external_id?: string | null
          id?: string
          match_score?: number | null
          matched_company_id?: string | null
          matched_development_id?: string | null
          municipality_id?: string | null
          raw_record_id?: string | null
          review_notes?: string | null
          review_status?: string
          reviewed_at?: string | null
          reviewed_by?: string | null
          source_id?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "discovery_candidates_matched_company_id_fkey"
            columns: ["matched_company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "discovery_candidates_matched_development_id_fkey"
            columns: ["matched_development_id"]
            isOneToOne: false
            referencedRelation: "app_development_data_quality"
            referencedColumns: ["development_id"]
          },
          {
            foreignKeyName: "discovery_candidates_matched_development_id_fkey"
            columns: ["matched_development_id"]
            isOneToOne: false
            referencedRelation: "app_published_developments"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "discovery_candidates_matched_development_id_fkey"
            columns: ["matched_development_id"]
            isOneToOne: false
            referencedRelation: "app_radar_developments"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "discovery_candidates_matched_development_id_fkey"
            columns: ["matched_development_id"]
            isOneToOne: false
            referencedRelation: "developments"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "discovery_candidates_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_municipality_market_summary"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "discovery_candidates_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_radar_candidates"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "discovery_candidates_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_radar_city_summary"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "discovery_candidates_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_radar_market_indicators"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "discovery_candidates_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_radar_source_coverage"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "discovery_candidates_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_source_coverage_summary"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "discovery_candidates_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "municipalities"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "discovery_candidates_raw_record_id_fkey"
            columns: ["raw_record_id"]
            isOneToOne: false
            referencedRelation: "app_radar_candidates"
            referencedColumns: ["raw_record_id"]
          },
          {
            foreignKeyName: "discovery_candidates_raw_record_id_fkey"
            columns: ["raw_record_id"]
            isOneToOne: false
            referencedRelation: "raw_records"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "discovery_candidates_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_candidates"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "discovery_candidates_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_collector_health"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "discovery_candidates_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_source_coverage"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "discovery_candidates_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_source_monitoring"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "discovery_candidates_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "sources"
            referencedColumns: ["id"]
          },
        ]
      }
      entity_match_candidates: {
        Row: {
          created_at: string
          entity_a: string
          entity_b: string
          entity_type: string
          id: string
          match_reasons: NonNullable<Json>
          match_score: number
          reviewed_at: string | null
          reviewed_by: string | null
          status: string
        }
        ComputedFields: never
        Insert: {
          created_at?: string
          entity_a: string
          entity_b: string
          entity_type: string
          id?: string
          match_reasons?: NonNullable<Json>
          match_score: number
          reviewed_at?: string | null
          reviewed_by?: string | null
          status?: string
        }
        Update: {
          created_at?: string
          entity_a?: string
          entity_b?: string
          entity_type?: string
          id?: string
          match_reasons?: NonNullable<Json>
          match_score?: number
          reviewed_at?: string | null
          reviewed_by?: string | null
          status?: string
        }
        Relationships: []
      }
      evidence: {
        Row: {
          company_id: string | null
          created_at: string
          development_id: string | null
          document_number: string | null
          evidence_type: string
          expiration_date: string | null
          id: string
          issue_date: string | null
          issuer: string | null
          metadata: NonNullable<Json>
          raw_record_id: string | null
          source_id: string | null
          source_url: string | null
          storage_path: string | null
          title: string | null
          verification_status: string
        }
        ComputedFields: never
        Insert: {
          company_id?: string | null
          created_at?: string
          development_id?: string | null
          document_number?: string | null
          evidence_type: string
          expiration_date?: string | null
          id?: string
          issue_date?: string | null
          issuer?: string | null
          metadata?: NonNullable<Json>
          raw_record_id?: string | null
          source_id?: string | null
          source_url?: string | null
          storage_path?: string | null
          title?: string | null
          verification_status?: string
        }
        Update: {
          company_id?: string | null
          created_at?: string
          development_id?: string | null
          document_number?: string | null
          evidence_type?: string
          expiration_date?: string | null
          id?: string
          issue_date?: string | null
          issuer?: string | null
          metadata?: NonNullable<Json>
          raw_record_id?: string | null
          source_id?: string | null
          source_url?: string | null
          storage_path?: string | null
          title?: string | null
          verification_status?: string
        }
        Relationships: [
          {
            foreignKeyName: "evidence_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "evidence_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "app_development_data_quality"
            referencedColumns: ["development_id"]
          },
          {
            foreignKeyName: "evidence_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "app_published_developments"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "evidence_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "app_radar_developments"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "evidence_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "developments"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "evidence_raw_record_id_fkey"
            columns: ["raw_record_id"]
            isOneToOne: false
            referencedRelation: "app_radar_candidates"
            referencedColumns: ["raw_record_id"]
          },
          {
            foreignKeyName: "evidence_raw_record_id_fkey"
            columns: ["raw_record_id"]
            isOneToOne: false
            referencedRelation: "raw_records"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "evidence_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_candidates"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "evidence_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_collector_health"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "evidence_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_source_coverage"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "evidence_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_source_monitoring"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "evidence_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "sources"
            referencedColumns: ["id"]
          },
        ]
      }
      field_observations: {
        Row: {
          confidence: string
          entity_id: string
          entity_type: string
          expires_at: string | null
          field_name: string
          field_value: Json | null
          id: string
          is_current: boolean
          normalized_value: Json | null
          observed_at: string
          raw_record_id: string | null
          source_id: string | null
          source_published_at: string | null
          verification_status: string
          verified_at: string | null
          verified_by: string | null
        }
        ComputedFields: never
        Insert: {
          confidence?: string
          entity_id: string
          entity_type: string
          expires_at?: string | null
          field_name: string
          field_value?: Json | null
          id?: string
          is_current?: boolean
          normalized_value?: Json | null
          observed_at?: string
          raw_record_id?: string | null
          source_id?: string | null
          source_published_at?: string | null
          verification_status?: string
          verified_at?: string | null
          verified_by?: string | null
        }
        Update: {
          confidence?: string
          entity_id?: string
          entity_type?: string
          expires_at?: string | null
          field_name?: string
          field_value?: Json | null
          id?: string
          is_current?: boolean
          normalized_value?: Json | null
          observed_at?: string
          raw_record_id?: string | null
          source_id?: string | null
          source_published_at?: string | null
          verification_status?: string
          verified_at?: string | null
          verified_by?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "field_observations_raw_record_id_fkey"
            columns: ["raw_record_id"]
            isOneToOne: false
            referencedRelation: "app_radar_candidates"
            referencedColumns: ["raw_record_id"]
          },
          {
            foreignKeyName: "field_observations_raw_record_id_fkey"
            columns: ["raw_record_id"]
            isOneToOne: false
            referencedRelation: "raw_records"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "field_observations_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_candidates"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "field_observations_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_collector_health"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "field_observations_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_source_coverage"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "field_observations_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_source_monitoring"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "field_observations_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "sources"
            referencedColumns: ["id"]
          },
        ]
      }
      lead_activity_events: {
        Row: {
          actor_user_id: string | null
          created_at: string
          event_type: string
          id: string
          lead_id: string
          notes: string | null
          payload: NonNullable<Json>
        }
        ComputedFields: never
        Insert: {
          actor_user_id?: string | null
          created_at?: string
          event_type: string
          id?: string
          lead_id: string
          notes?: string | null
          payload?: NonNullable<Json>
        }
        Update: {
          actor_user_id?: string | null
          created_at?: string
          event_type?: string
          id?: string
          lead_id?: string
          notes?: string | null
          payload?: NonNullable<Json>
        }
        Relationships: [
          {
            foreignKeyName: "lead_activity_events_lead_id_fkey"
            columns: ["lead_id"]
            isOneToOne: false
            referencedRelation: "lead_inquiries"
            referencedColumns: ["id"]
          },
        ]
      }
      lead_inquiries: {
        Row: {
          assigned_to: string | null
          consent_at: string | null
          consent_to_contact: boolean
          created_at: string
          customer_user_id: string | null
          development_id: string
          email: string | null
          full_name: string
          id: string
          message: string | null
          phone: string | null
          preferred_contact_channel: string
          source_channel: string
          status: string
          unit_id: string | null
          updated_at: string
        }
        ComputedFields: never
        Insert: {
          assigned_to?: string | null
          consent_at?: string | null
          consent_to_contact?: boolean
          created_at?: string
          customer_user_id?: string | null
          development_id: string
          email?: string | null
          full_name: string
          id?: string
          message?: string | null
          phone?: string | null
          preferred_contact_channel?: string
          source_channel?: string
          status?: string
          unit_id?: string | null
          updated_at?: string
        }
        Update: {
          assigned_to?: string | null
          consent_at?: string | null
          consent_to_contact?: boolean
          created_at?: string
          customer_user_id?: string | null
          development_id?: string
          email?: string | null
          full_name?: string
          id?: string
          message?: string | null
          phone?: string | null
          preferred_contact_channel?: string
          source_channel?: string
          status?: string
          unit_id?: string | null
          updated_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "lead_inquiries_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "app_development_data_quality"
            referencedColumns: ["development_id"]
          },
          {
            foreignKeyName: "lead_inquiries_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "app_published_developments"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "lead_inquiries_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "app_radar_developments"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "lead_inquiries_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "developments"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "lead_inquiries_unit_id_fkey"
            columns: ["unit_id"]
            isOneToOne: false
            referencedRelation: "app_public_development_units"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "lead_inquiries_unit_id_fkey"
            columns: ["unit_id"]
            isOneToOne: false
            referencedRelation: "units"
            referencedColumns: ["id"]
          },
        ]
      }
      market_indicator_observations: {
        Row: {
          captured_at: string
          confidence: string
          id: string
          indicator_id: string
          metadata: NonNullable<Json>
          municipality_id: string | null
          observed_date: string
          reference_period: string | null
          source_id: string | null
          source_url: string | null
          value: number
        }
        ComputedFields: never
        Insert: {
          captured_at?: string
          confidence?: string
          id?: string
          indicator_id: string
          metadata?: NonNullable<Json>
          municipality_id?: string | null
          observed_date: string
          reference_period?: string | null
          source_id?: string | null
          source_url?: string | null
          value: number
        }
        Update: {
          captured_at?: string
          confidence?: string
          id?: string
          indicator_id?: string
          metadata?: NonNullable<Json>
          municipality_id?: string | null
          observed_date?: string
          reference_period?: string | null
          source_id?: string | null
          source_url?: string | null
          value?: number
        }
        Relationships: [
          {
            foreignKeyName: "market_indicator_observations_indicator_id_fkey"
            columns: ["indicator_id"]
            isOneToOne: false
            referencedRelation: "market_indicators"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "market_indicator_observations_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_municipality_market_summary"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "market_indicator_observations_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_radar_candidates"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "market_indicator_observations_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_radar_city_summary"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "market_indicator_observations_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_radar_market_indicators"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "market_indicator_observations_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_radar_source_coverage"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "market_indicator_observations_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_source_coverage_summary"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "market_indicator_observations_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "municipalities"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "market_indicator_observations_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_candidates"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "market_indicator_observations_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_collector_health"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "market_indicator_observations_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_source_coverage"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "market_indicator_observations_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_source_monitoring"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "market_indicator_observations_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "sources"
            referencedColumns: ["id"]
          },
        ]
      }
      market_indicators: {
        Row: {
          category: string
          code: string
          created_at: string
          description: string | null
          frequency: string
          id: string
          is_active: boolean
          name: string
          provider: string | null
          source_id: string | null
          unit: string
          updated_at: string
        }
        ComputedFields: never
        Insert: {
          category: string
          code: string
          created_at?: string
          description?: string | null
          frequency: string
          id?: string
          is_active?: boolean
          name: string
          provider?: string | null
          source_id?: string | null
          unit: string
          updated_at?: string
        }
        Update: {
          category?: string
          code?: string
          created_at?: string
          description?: string | null
          frequency?: string
          id?: string
          is_active?: boolean
          name?: string
          provider?: string | null
          source_id?: string | null
          unit?: string
          updated_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "market_indicators_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_candidates"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "market_indicators_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_collector_health"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "market_indicators_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_source_coverage"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "market_indicators_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_source_monitoring"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "market_indicators_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "sources"
            referencedColumns: ["id"]
          },
        ]
      }
      municipalities: {
        Row: {
          created_at: string
          ibge_code: string
          id: string
          is_active: boolean
          name: string
          state_code: string
        }
        ComputedFields: never
        Insert: {
          created_at?: string
          ibge_code: string
          id?: string
          is_active?: boolean
          name: string
          state_code?: string
        }
        Update: {
          created_at?: string
          ibge_code?: string
          id?: string
          is_active?: boolean
          name?: string
          state_code?: string
        }
        Relationships: []
      }
      notifications: {
        Row: {
          body: string
          created_at: string
          data: NonNullable<Json>
          id: string
          notification_type: string | null
          read_at: string | null
          title: string
          user_id: string | null
        }
        ComputedFields: never
        Insert: {
          body: string
          created_at?: string
          data?: NonNullable<Json>
          id?: string
          notification_type?: string | null
          read_at?: string | null
          title: string
          user_id?: string | null
        }
        Update: {
          body?: string
          created_at?: string
          data?: NonNullable<Json>
          id?: string
          notification_type?: string | null
          read_at?: string | null
          title?: string
          user_id?: string | null
        }
        Relationships: []
      }
      profiles: {
        Row: {
          avatar_url: string | null
          created_at: string
          email: string | null
          full_name: string | null
          id: string
          is_active: boolean
          phone: string | null
          role: string
          updated_at: string
        }
        ComputedFields: never
        Insert: {
          avatar_url?: string | null
          created_at?: string
          email?: string | null
          full_name?: string | null
          id: string
          is_active?: boolean
          phone?: string | null
          role?: string
          updated_at?: string
        }
        Update: {
          avatar_url?: string | null
          created_at?: string
          email?: string | null
          full_name?: string | null
          id?: string
          is_active?: boolean
          phone?: string | null
          role?: string
          updated_at?: string
        }
        Relationships: []
      }
      property_visit_requests: {
        Row: {
          assigned_to: string | null
          created_at: string
          customer_notes: string | null
          customer_user_id: string | null
          development_id: string
          id: string
          internal_notes: string | null
          lead_id: string | null
          preferred_date: string | null
          preferred_period: string | null
          scheduled_at: string | null
          status: string
          unit_id: string | null
          updated_at: string
        }
        ComputedFields: never
        Insert: {
          assigned_to?: string | null
          created_at?: string
          customer_notes?: string | null
          customer_user_id?: string | null
          development_id: string
          id?: string
          internal_notes?: string | null
          lead_id?: string | null
          preferred_date?: string | null
          preferred_period?: string | null
          scheduled_at?: string | null
          status?: string
          unit_id?: string | null
          updated_at?: string
        }
        Update: {
          assigned_to?: string | null
          created_at?: string
          customer_notes?: string | null
          customer_user_id?: string | null
          development_id?: string
          id?: string
          internal_notes?: string | null
          lead_id?: string | null
          preferred_date?: string | null
          preferred_period?: string | null
          scheduled_at?: string | null
          status?: string
          unit_id?: string | null
          updated_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "property_visit_requests_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "app_development_data_quality"
            referencedColumns: ["development_id"]
          },
          {
            foreignKeyName: "property_visit_requests_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "app_published_developments"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "property_visit_requests_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "app_radar_developments"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "property_visit_requests_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "developments"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "property_visit_requests_lead_id_fkey"
            columns: ["lead_id"]
            isOneToOne: false
            referencedRelation: "lead_inquiries"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "property_visit_requests_unit_id_fkey"
            columns: ["unit_id"]
            isOneToOne: false
            referencedRelation: "app_public_development_units"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "property_visit_requests_unit_id_fkey"
            columns: ["unit_id"]
            isOneToOne: false
            referencedRelation: "units"
            referencedColumns: ["id"]
          },
        ]
      }
      raw_records: {
        Row: {
          captured_at: string
          collection_run_id: string | null
          endpoint_id: string | null
          external_id: string | null
          id: string
          payload: NonNullable<Json>
          payload_hash: string | null
          processed_at: string | null
          processing_error: string | null
          processing_status: string
          record_type: string | null
          source_id: string | null
          source_url: string | null
        }
        ComputedFields: never
        Insert: {
          captured_at?: string
          collection_run_id?: string | null
          endpoint_id?: string | null
          external_id?: string | null
          id?: string
          payload: NonNullable<Json>
          payload_hash?: string | null
          processed_at?: string | null
          processing_error?: string | null
          processing_status?: string
          record_type?: string | null
          source_id?: string | null
          source_url?: string | null
        }
        Update: {
          captured_at?: string
          collection_run_id?: string | null
          endpoint_id?: string | null
          external_id?: string | null
          id?: string
          payload?: NonNullable<Json>
          payload_hash?: string | null
          processed_at?: string | null
          processing_error?: string | null
          processing_status?: string
          record_type?: string | null
          source_id?: string | null
          source_url?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "raw_records_collection_run_id_fkey"
            columns: ["collection_run_id"]
            isOneToOne: false
            referencedRelation: "collection_runs"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "raw_records_endpoint_id_fkey"
            columns: ["endpoint_id"]
            isOneToOne: false
            referencedRelation: "app_radar_collector_health"
            referencedColumns: ["endpoint_id"]
          },
          {
            foreignKeyName: "raw_records_endpoint_id_fkey"
            columns: ["endpoint_id"]
            isOneToOne: false
            referencedRelation: "source_endpoints"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "raw_records_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_candidates"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "raw_records_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_collector_health"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "raw_records_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_source_coverage"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "raw_records_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_source_monitoring"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "raw_records_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "sources"
            referencedColumns: ["id"]
          },
        ]
      }
      saved_searches: {
        Row: {
          alert_frequency: string
          created_at: string
          filters: NonNullable<Json>
          id: string
          is_active: boolean
          last_notified_at: string | null
          name: string
          updated_at: string
          user_id: string
        }
        ComputedFields: never
        Insert: {
          alert_frequency?: string
          created_at?: string
          filters?: NonNullable<Json>
          id?: string
          is_active?: boolean
          last_notified_at?: string | null
          name?: string
          updated_at?: string
          user_id: string
        }
        Update: {
          alert_frequency?: string
          created_at?: string
          filters?: NonNullable<Json>
          id?: string
          is_active?: boolean
          last_notified_at?: string | null
          name?: string
          updated_at?: string
          user_id?: string
        }
        Relationships: []
      }
      source_endpoints: {
        Row: {
          access_notes: string | null
          code: string
          created_at: string
          endpoint_url: string | null
          format: string | null
          id: string
          is_enabled: boolean
          last_checked_at: string | null
          method: string
          schedule_cron: string | null
          source_id: string
        }
        ComputedFields: never
        Insert: {
          access_notes?: string | null
          code: string
          created_at?: string
          endpoint_url?: string | null
          format?: string | null
          id?: string
          is_enabled?: boolean
          last_checked_at?: string | null
          method?: string
          schedule_cron?: string | null
          source_id: string
        }
        Update: {
          access_notes?: string | null
          code?: string
          created_at?: string
          endpoint_url?: string | null
          format?: string | null
          id?: string
          is_enabled?: boolean
          last_checked_at?: string | null
          method?: string
          schedule_cron?: string | null
          source_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "source_endpoints_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_candidates"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "source_endpoints_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_collector_health"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "source_endpoints_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_source_coverage"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "source_endpoints_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_source_monitoring"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "source_endpoints_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "sources"
            referencedColumns: ["id"]
          },
        ]
      }
      source_municipality_coverage: {
        Row: {
          configuration: NonNullable<Json>
          coverage_notes: string | null
          coverage_scope: string
          coverage_status: string
          created_at: string
          evidence_url: string | null
          id: string
          last_checked_at: string | null
          last_success_at: string | null
          municipality_id: string
          source_id: string
          updated_at: string
        }
        ComputedFields: never
        Insert: {
          configuration?: NonNullable<Json>
          coverage_notes?: string | null
          coverage_scope: string
          coverage_status?: string
          created_at?: string
          evidence_url?: string | null
          id?: string
          last_checked_at?: string | null
          last_success_at?: string | null
          municipality_id: string
          source_id: string
          updated_at?: string
        }
        Update: {
          configuration?: NonNullable<Json>
          coverage_notes?: string | null
          coverage_scope?: string
          coverage_status?: string
          created_at?: string
          evidence_url?: string | null
          id?: string
          last_checked_at?: string | null
          last_success_at?: string | null
          municipality_id?: string
          source_id?: string
          updated_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "source_municipality_coverage_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_municipality_market_summary"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "source_municipality_coverage_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_radar_candidates"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "source_municipality_coverage_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_radar_city_summary"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "source_municipality_coverage_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_radar_market_indicators"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "source_municipality_coverage_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_radar_source_coverage"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "source_municipality_coverage_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_source_coverage_summary"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "source_municipality_coverage_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "municipalities"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "source_municipality_coverage_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_candidates"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "source_municipality_coverage_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_collector_health"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "source_municipality_coverage_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_source_coverage"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "source_municipality_coverage_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_source_monitoring"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "source_municipality_coverage_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "sources"
            referencedColumns: ["id"]
          },
        ]
      }
      sources: {
        Row: {
          access_method: string | null
          base_url: string | null
          category: string
          code: string
          created_at: string
          default_frequency: string | null
          id: string
          is_active: boolean
          name: string
          notes: string | null
          permission_status: string
          reliability_level: number | null
          terms_url: string | null
          updated_at: string
        }
        ComputedFields: never
        Insert: {
          access_method?: string | null
          base_url?: string | null
          category: string
          code: string
          created_at?: string
          default_frequency?: string | null
          id?: string
          is_active?: boolean
          name: string
          notes?: string | null
          permission_status?: string
          reliability_level?: number | null
          terms_url?: string | null
          updated_at?: string
        }
        Update: {
          access_method?: string | null
          base_url?: string | null
          category?: string
          code?: string
          created_at?: string
          default_frequency?: string | null
          id?: string
          is_active?: boolean
          name?: string
          notes?: string | null
          permission_status?: string
          reliability_level?: number | null
          terms_url?: string | null
          updated_at?: string
        }
        Relationships: []
      }
      unit_availability_history: {
        Row: {
          confidence: string
          id: string
          new_status: string
          observed_at: string
          previous_status: string | null
          source_id: string | null
          source_url: string | null
          unit_id: string
        }
        ComputedFields: never
        Insert: {
          confidence?: string
          id?: string
          new_status: string
          observed_at?: string
          previous_status?: string | null
          source_id?: string | null
          source_url?: string | null
          unit_id: string
        }
        Update: {
          confidence?: string
          id?: string
          new_status?: string
          observed_at?: string
          previous_status?: string | null
          source_id?: string | null
          source_url?: string | null
          unit_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "unit_availability_history_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_candidates"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "unit_availability_history_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_collector_health"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "unit_availability_history_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_source_coverage"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "unit_availability_history_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_source_monitoring"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "unit_availability_history_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "sources"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "unit_availability_history_unit_id_fkey"
            columns: ["unit_id"]
            isOneToOne: false
            referencedRelation: "app_public_development_units"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "unit_availability_history_unit_id_fkey"
            columns: ["unit_id"]
            isOneToOne: false
            referencedRelation: "units"
            referencedColumns: ["id"]
          },
        ]
      }
      unit_offers: {
        Row: {
          availability_claim: string | null
          broker_commission_percent: number | null
          confidence: string
          currency: string
          development_id: string
          discount_amount: number | null
          discount_percent: number | null
          down_payment: number | null
          id: string
          observed_at: string
          offer_status: string
          payment_conditions: NonNullable<Json>
          payment_terms: string | null
          price: number | null
          price_per_m2: number | null
          promotion: string | null
          source_id: string | null
          source_url: string | null
          unit_id: string | null
          valid_until: string | null
        }
        ComputedFields: never
        Insert: {
          availability_claim?: string | null
          broker_commission_percent?: number | null
          confidence?: string
          currency?: string
          development_id: string
          discount_amount?: number | null
          discount_percent?: number | null
          down_payment?: number | null
          id?: string
          observed_at?: string
          offer_status?: string
          payment_conditions?: NonNullable<Json>
          payment_terms?: string | null
          price?: number | null
          price_per_m2?: number | null
          promotion?: string | null
          source_id?: string | null
          source_url?: string | null
          unit_id?: string | null
          valid_until?: string | null
        }
        Update: {
          availability_claim?: string | null
          broker_commission_percent?: number | null
          confidence?: string
          currency?: string
          development_id?: string
          discount_amount?: number | null
          discount_percent?: number | null
          down_payment?: number | null
          id?: string
          observed_at?: string
          offer_status?: string
          payment_conditions?: NonNullable<Json>
          payment_terms?: string | null
          price?: number | null
          price_per_m2?: number | null
          promotion?: string | null
          source_id?: string | null
          source_url?: string | null
          unit_id?: string | null
          valid_until?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "unit_offers_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "app_development_data_quality"
            referencedColumns: ["development_id"]
          },
          {
            foreignKeyName: "unit_offers_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "app_published_developments"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "unit_offers_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "app_radar_developments"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "unit_offers_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "developments"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "unit_offers_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_candidates"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "unit_offers_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_collector_health"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "unit_offers_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_source_coverage"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "unit_offers_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_source_monitoring"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "unit_offers_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "sources"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "unit_offers_unit_id_fkey"
            columns: ["unit_id"]
            isOneToOne: false
            referencedRelation: "app_public_development_units"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "unit_offers_unit_id_fkey"
            columns: ["unit_id"]
            isOneToOne: false
            referencedRelation: "units"
            referencedColumns: ["id"]
          },
        ]
      }
      units: {
        Row: {
          availability_status: string
          bathrooms: number | null
          bedrooms: number | null
          created_at: string
          development_id: string
          external_code: string | null
          floor_label: string | null
          id: string
          is_new: boolean
          orientation: string | null
          parking_spaces: number | null
          private_area_m2: number | null
          suites: number | null
          tower: string | null
          unit_number: string | null
          unit_type: string | null
          updated_at: string
        }
        ComputedFields: never
        Insert: {
          availability_status?: string
          bathrooms?: number | null
          bedrooms?: number | null
          created_at?: string
          development_id: string
          external_code?: string | null
          floor_label?: string | null
          id?: string
          is_new?: boolean
          orientation?: string | null
          parking_spaces?: number | null
          private_area_m2?: number | null
          suites?: number | null
          tower?: string | null
          unit_number?: string | null
          unit_type?: string | null
          updated_at?: string
        }
        Update: {
          availability_status?: string
          bathrooms?: number | null
          bedrooms?: number | null
          created_at?: string
          development_id?: string
          external_code?: string | null
          floor_label?: string | null
          id?: string
          is_new?: boolean
          orientation?: string | null
          parking_spaces?: number | null
          private_area_m2?: number | null
          suites?: number | null
          tower?: string | null
          unit_number?: string | null
          unit_type?: string | null
          updated_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "units_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "app_development_data_quality"
            referencedColumns: ["development_id"]
          },
          {
            foreignKeyName: "units_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "app_published_developments"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "units_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "app_radar_developments"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "units_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "developments"
            referencedColumns: ["id"]
          },
        ]
      }
      user_favorites: {
        Row: {
          created_at: string
          development_id: string
          id: string
          user_id: string
        }
        ComputedFields: never
        Insert: {
          created_at?: string
          development_id: string
          id?: string
          user_id: string
        }
        Update: {
          created_at?: string
          development_id?: string
          id?: string
          user_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "user_favorites_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "app_development_data_quality"
            referencedColumns: ["development_id"]
          },
          {
            foreignKeyName: "user_favorites_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "app_published_developments"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "user_favorites_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "app_radar_developments"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "user_favorites_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "developments"
            referencedColumns: ["id"]
          },
        ]
      }
      user_notification_preferences: {
        Row: {
          availability_alerts: boolean
          email_enabled: boolean
          marketing_messages: boolean
          price_change_alerts: boolean
          push_enabled: boolean
          quiet_hours_end: string | null
          quiet_hours_start: string | null
          saved_search_alerts: boolean
          updated_at: string
          user_id: string
          whatsapp_enabled: boolean
        }
        ComputedFields: never
        Insert: {
          availability_alerts?: boolean
          email_enabled?: boolean
          marketing_messages?: boolean
          price_change_alerts?: boolean
          push_enabled?: boolean
          quiet_hours_end?: string | null
          quiet_hours_start?: string | null
          saved_search_alerts?: boolean
          updated_at?: string
          user_id: string
          whatsapp_enabled?: boolean
        }
        Update: {
          availability_alerts?: boolean
          email_enabled?: boolean
          marketing_messages?: boolean
          price_change_alerts?: boolean
          push_enabled?: boolean
          quiet_hours_end?: string | null
          quiet_hours_start?: string | null
          saved_search_alerts?: boolean
          updated_at?: string
          user_id?: string
          whatsapp_enabled?: boolean
        }
        Relationships: []
      }
    }
    Views: {
      app_candidate_review_queue: {
        Row: {
          candidate_name: string | null
          candidate_payload: Json | null
          candidate_type: string | null
          claim_status: string | null
          company_hint: string | null
          confidence: string | null
          created_at: string | null
          external_id: string | null
          id: string | null
          match_score: number | null
          matched_company_id: string | null
          matched_development_id: string | null
          municipality_ibge_code: string | null
          municipality_name: string | null
          neighborhood_hint: string | null
          observed_on: string | null
          review_notes: string | null
          review_status: string | null
          reviewed_at: string | null
          reviewed_by: string | null
          source_code: string | null
          source_name: string | null
          source_type: string | null
          source_url: string | null
          validation_required: Json | null
        }
        ComputedFields: never
        Relationships: [
          {
            foreignKeyName: "discovery_candidates_matched_company_id_fkey"
            columns: ["matched_company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "discovery_candidates_matched_development_id_fkey"
            columns: ["matched_development_id"]
            isOneToOne: false
            referencedRelation: "app_development_data_quality"
            referencedColumns: ["development_id"]
          },
          {
            foreignKeyName: "discovery_candidates_matched_development_id_fkey"
            columns: ["matched_development_id"]
            isOneToOne: false
            referencedRelation: "app_published_developments"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "discovery_candidates_matched_development_id_fkey"
            columns: ["matched_development_id"]
            isOneToOne: false
            referencedRelation: "app_radar_developments"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "discovery_candidates_matched_development_id_fkey"
            columns: ["matched_development_id"]
            isOneToOne: false
            referencedRelation: "developments"
            referencedColumns: ["id"]
          },
        ]
      }
      app_dashboard_overview: {
        Row: {
          active_visit_requests: number | null
          calculated_at: string | null
          candidates_pending_review: number | null
          candidates_total: number | null
          collection_runs_failed: number | null
          collection_runs_total: number | null
          companies_active: number | null
          companies_total: number | null
          developments_pending_verification: number | null
          developments_published: number | null
          developments_total: number | null
          developments_verified: number | null
          documents_total: number | null
          evidence_total: number | null
          offers_observed_last_30d: number | null
          offers_stale: number | null
          offers_total: number | null
          open_leads: number | null
          units_claimed_available: number | null
          units_total: number | null
        }
        ComputedFields: never
        Relationships: []
      }
      app_development_data_quality: {
        Row: {
          construction_status: string | null
          development_id: string | null
          development_name: string | null
          is_new_property: boolean | null
          is_published: boolean | null
          municipality_id: string | null
          municipality_name: string | null
          quality_flags: string[] | null
          sales_status: string | null
          updated_at: string | null
          verification_status: string | null
        }
        ComputedFields: never
        Relationships: [
          {
            foreignKeyName: "developments_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_municipality_market_summary"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "developments_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_radar_candidates"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "developments_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_radar_city_summary"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "developments_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_radar_market_indicators"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "developments_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_radar_source_coverage"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "developments_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_source_coverage_summary"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "developments_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "municipalities"
            referencedColumns: ["id"]
          },
        ]
      }
      app_development_inventory_latest: {
        Row: {
          availability_percent: number | null
          captured_at: string | null
          confidence: string | null
          development_id: string | null
          development_name: string | null
          evidence_id: string | null
          municipality_id: string | null
          municipality_name: string | null
          sell_through_percent: number | null
          snapshot_date: string | null
          source_id: string | null
          source_url: string | null
          total_units: number | null
          units_available: number | null
          units_released: number | null
          units_reserved: number | null
          units_sold: number | null
          units_unreleased: number | null
        }
        ComputedFields: never
        Relationships: [
          {
            foreignKeyName: "development_inventory_snapshots_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "app_development_data_quality"
            referencedColumns: ["development_id"]
          },
          {
            foreignKeyName: "development_inventory_snapshots_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "app_published_developments"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "development_inventory_snapshots_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "app_radar_developments"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "development_inventory_snapshots_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "developments"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "development_inventory_snapshots_evidence_id_fkey"
            columns: ["evidence_id"]
            isOneToOne: false
            referencedRelation: "evidence"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "development_inventory_snapshots_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_candidates"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "development_inventory_snapshots_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_collector_health"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "development_inventory_snapshots_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_source_coverage"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "development_inventory_snapshots_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_source_monitoring"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "development_inventory_snapshots_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "sources"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "developments_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_municipality_market_summary"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "developments_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_radar_candidates"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "developments_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_radar_city_summary"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "developments_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_radar_market_indicators"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "developments_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_radar_source_coverage"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "developments_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_source_coverage_summary"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "developments_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "municipalities"
            referencedColumns: ["id"]
          },
        ]
      }
      app_lead_pipeline_summary: {
        Row: {
          latest_lead_at: string | null
          leads_last_30d: number | null
          leads_last_7d: number | null
          leads_total: number | null
          leads_unassigned: number | null
          oldest_lead_at: string | null
          status: string | null
        }
        ComputedFields: never
        Relationships: []
      }
      app_market_indicator_latest: {
        Row: {
          captured_at: string | null
          category: string | null
          confidence: string | null
          frequency: string | null
          indicator_code: string | null
          indicator_name: string | null
          municipality_name: string | null
          observed_date: string | null
          provider: string | null
          reference_period: string | null
          source_url: string | null
          unit: string | null
          value: number | null
        }
        ComputedFields: never
        Relationships: []
      }
      app_market_price_benchmarks: {
        Row: {
          average_price_per_m2: number | null
          average_total_price: number | null
          development_type: string | null
          developments_with_offers: number | null
          latest_observation_at: string | null
          maximum_total_price: number | null
          median_price_per_m2: number | null
          median_total_price: number | null
          minimum_total_price: number | null
          municipality_id: string | null
          municipality_name: string | null
          observations_last_30d: number | null
          offer_observations: number | null
        }
        ComputedFields: never
        Relationships: [
          {
            foreignKeyName: "developments_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_municipality_market_summary"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "developments_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_radar_candidates"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "developments_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_radar_city_summary"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "developments_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_radar_market_indicators"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "developments_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_radar_source_coverage"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "developments_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_source_coverage_summary"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "developments_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "municipalities"
            referencedColumns: ["id"]
          },
        ]
      }
      app_municipality_market_summary: {
        Row: {
          candidates_pending_review: number | null
          candidates_total: number | null
          companies_total: number | null
          developments_published: number | null
          developments_total: number | null
          developments_verified: number | null
          latest_offer_observed_at: string | null
          municipality_ibge_code: string | null
          municipality_id: string | null
          municipality_name: string | null
          offers_last_30d: number | null
          units_claimed_available: number | null
          units_total: number | null
        }
        ComputedFields: never
        Relationships: []
      }
      app_municipality_supply_summary: {
        Row: {
          developments_with_inventory: number | null
          latest_snapshot_date: string | null
          municipality_id: string | null
          municipality_name: string | null
          sell_through_percent: number | null
          total_units_reported: number | null
          units_available_reported: number | null
          units_released_reported: number | null
          units_reserved_reported: number | null
          units_sold_reported: number | null
          units_unreleased_reported: number | null
        }
        ComputedFields: never
        Relationships: [
          {
            foreignKeyName: "developments_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_municipality_market_summary"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "developments_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_radar_candidates"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "developments_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_radar_city_summary"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "developments_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_radar_market_indicators"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "developments_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_radar_source_coverage"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "developments_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_source_coverage_summary"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "developments_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "municipalities"
            referencedColumns: ["id"]
          },
        ]
      }
      app_offer_freshness: {
        Row: {
          age_days: number | null
          availability_claim: string | null
          broker_commission_percent: number | null
          confidence: string | null
          currency: string | null
          development_id: string | null
          development_name: string | null
          discount_amount: number | null
          discount_percent: number | null
          down_payment: number | null
          freshness_status: string | null
          municipality_id: string | null
          municipality_name: string | null
          observed_at: string | null
          offer_id: string | null
          offer_status: string | null
          payment_conditions: Json | null
          payment_terms: string | null
          price: number | null
          price_per_m2: number | null
          source_id: string | null
          source_name: string | null
          source_url: string | null
          unit_id: string | null
          valid_until: string | null
        }
        ComputedFields: never
        Relationships: [
          {
            foreignKeyName: "developments_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_municipality_market_summary"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "developments_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_radar_candidates"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "developments_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_radar_city_summary"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "developments_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_radar_market_indicators"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "developments_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_radar_source_coverage"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "developments_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_source_coverage_summary"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "developments_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "municipalities"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "unit_offers_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "app_development_data_quality"
            referencedColumns: ["development_id"]
          },
          {
            foreignKeyName: "unit_offers_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "app_published_developments"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "unit_offers_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "app_radar_developments"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "unit_offers_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "developments"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "unit_offers_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_candidates"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "unit_offers_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_collector_health"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "unit_offers_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_radar_source_coverage"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "unit_offers_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "app_source_monitoring"
            referencedColumns: ["source_id"]
          },
          {
            foreignKeyName: "unit_offers_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "sources"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "unit_offers_unit_id_fkey"
            columns: ["unit_id"]
            isOneToOne: false
            referencedRelation: "app_public_development_units"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "unit_offers_unit_id_fkey"
            columns: ["unit_id"]
            isOneToOne: false
            referencedRelation: "units"
            referencedColumns: ["id"]
          },
        ]
      }
      app_public_development_offers: {
        Row: {
          availability_claim: string | null
          confidence: string | null
          currency: string | null
          development_id: string | null
          down_payment: number | null
          id: string | null
          observed_at: string | null
          offer_status: string | null
          payment_conditions: Json | null
          payment_terms: string | null
          price: number | null
          price_per_m2: number | null
          promotion: string | null
          source_url: string | null
          unit_id: string | null
          valid_until: string | null
        }
        ComputedFields: never
        Relationships: [
          {
            foreignKeyName: "unit_offers_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "app_development_data_quality"
            referencedColumns: ["development_id"]
          },
          {
            foreignKeyName: "unit_offers_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "app_published_developments"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "unit_offers_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "app_radar_developments"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "unit_offers_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "developments"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "unit_offers_unit_id_fkey"
            columns: ["unit_id"]
            isOneToOne: false
            referencedRelation: "app_public_development_units"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "unit_offers_unit_id_fkey"
            columns: ["unit_id"]
            isOneToOne: false
            referencedRelation: "units"
            referencedColumns: ["id"]
          },
        ]
      }
      app_public_development_units: {
        Row: {
          availability_status: string | null
          bathrooms: number | null
          bedrooms: number | null
          development_id: string | null
          external_code: string | null
          floor_label: string | null
          id: string | null
          parking_spaces: number | null
          private_area_m2: number | null
          suites: number | null
          tower: string | null
          unit_number: string | null
          unit_type: string | null
          updated_at: string | null
        }
        ComputedFields: never
        Relationships: [
          {
            foreignKeyName: "units_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "app_development_data_quality"
            referencedColumns: ["development_id"]
          },
          {
            foreignKeyName: "units_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "app_published_developments"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "units_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "app_radar_developments"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "units_development_id_fkey"
            columns: ["development_id"]
            isOneToOne: false
            referencedRelation: "developments"
            referencedColumns: ["id"]
          },
        ]
      }
      app_published_developments: {
        Row: {
          actual_delivery_date: string | null
          address_text: string | null
          bathrooms_max: number | null
          bathrooms_min: number | null
          bedrooms_max: number | null
          bedrooms_min: number | null
          built_area_m2: number | null
          construction_status: string | null
          created_at: string | null
          description: string | null
          development_type: string | null
          expected_delivery_date: string | null
          floors_count: number | null
          id: string | null
          land_area_m2: number | null
          latitude: number | null
          launch_date: string | null
          longitude: number | null
          municipality_ibge_code: string | null
          municipality_id: string | null
          municipality_name: string | null
          name: string | null
          neighborhood: string | null
          parking_spaces: number | null
          postal_code: string | null
          private_area_max_m2: number | null
          private_area_min_m2: number | null
          sales_status: string | null
          slug: string | null
          subtype: string | null
          total_units: number | null
          towers_count: number | null
          updated_at: string | null
          verification_status: string | null
        }
        ComputedFields: never
        Relationships: [
          {
            foreignKeyName: "developments_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_municipality_market_summary"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "developments_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_radar_candidates"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "developments_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_radar_city_summary"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "developments_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_radar_market_indicators"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "developments_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_radar_source_coverage"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "developments_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_source_coverage_summary"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "developments_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "municipalities"
            referencedColumns: ["id"]
          },
        ]
      }
      app_radar_candidates: {
        Row: {
          candidate_id: string | null
          candidate_name: string | null
          candidate_payload: Json | null
          candidate_type: string | null
          captured_at: string | null
          created_at: string | null
          external_id: string | null
          ibge_code: string | null
          match_score: number | null
          municipality_id: string | null
          municipality_name: string | null
          processing_status: string | null
          raw_payload: Json | null
          raw_record_id: string | null
          record_type: string | null
          review_notes: string | null
          review_status: string | null
          source_code: string | null
          source_id: string | null
          source_name: string | null
          source_permission_status: string | null
          source_url: string | null
        }
        ComputedFields: never
        Relationships: []
      }
      app_radar_city_summary: {
        Row: {
          candidate_count: number | null
          declared_unit_count: number | null
          development_count: number | null
          ibge_code: string | null
          indicator_count: number | null
          last_collection_at: string | null
          last_collection_status: string | null
          last_records_new: number | null
          last_records_seen: number | null
          latest_indicator_date: string | null
          latest_verified_indicator_date: string | null
          municipality_id: string | null
          municipality_name: string | null
          offer_count: number | null
          pending_indicator_count: number | null
          pending_review_count: number | null
          unit_count: number | null
          verified_development_count: number | null
          verified_indicator_count: number | null
        }
        ComputedFields: never
        Relationships: []
      }
      app_radar_collector_health: {
        Row: {
          endpoint_code: string | null
          endpoint_id: string | null
          endpoint_url: string | null
          error_message: string | null
          format: string | null
          is_enabled: boolean | null
          last_checked_at: string | null
          latest_finished_at: string | null
          latest_started_at: string | null
          latest_status: string | null
          permission_status: string | null
          records_changed: number | null
          records_new: number | null
          records_rejected: number | null
          records_seen: number | null
          schedule_cron: string | null
          source_active: boolean | null
          source_code: string | null
          source_id: string | null
          source_name: string | null
        }
        ComputedFields: never
        Relationships: []
      }
      app_radar_developments: {
        Row: {
          actual_delivery_date: string | null
          address_text: string | null
          bathrooms_max: number | null
          bathrooms_min: number | null
          bedrooms_max: number | null
          bedrooms_min: number | null
          building_permit: string | null
          built_area_m2: number | null
          construction_status: string | null
          created_at: string | null
          description: string | null
          development_type: string | null
          evidence_count: number | null
          expected_delivery_date: string | null
          floors_count: number | null
          habite_se: string | null
          ibge_code: string | null
          id: string | null
          incorporation_registration: string | null
          is_new_property: boolean | null
          is_published: boolean | null
          land_area_m2: number | null
          latitude: number | null
          launch_date: string | null
          longitude: number | null
          municipality_id: string | null
          municipality_name: string | null
          name: string | null
          neighborhood: string | null
          official_evidence_count: number | null
          parking_spaces: number | null
          postal_code: string | null
          private_area_max_m2: number | null
          private_area_min_m2: number | null
          sales_status: string | null
          slug: string | null
          subtype: string | null
          total_units: number | null
          towers_count: number | null
          updated_at: string | null
          verification_status: string | null
        }
        ComputedFields: never
        Relationships: [
          {
            foreignKeyName: "developments_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_municipality_market_summary"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "developments_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_radar_candidates"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "developments_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_radar_city_summary"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "developments_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_radar_market_indicators"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "developments_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_radar_source_coverage"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "developments_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "app_source_coverage_summary"
            referencedColumns: ["municipality_id"]
          },
          {
            foreignKeyName: "developments_municipality_id_fkey"
            columns: ["municipality_id"]
            isOneToOne: false
            referencedRelation: "municipalities"
            referencedColumns: ["id"]
          },
        ]
      }
      app_radar_market_indicators: {
        Row: {
          captured_at: string | null
          category: string | null
          confidence: string | null
          ibge_code: string | null
          indicator_code: string | null
          indicator_name: string | null
          is_publishable: boolean | null
          metadata: Json | null
          municipality_id: string | null
          municipality_name: string | null
          observation_id: string | null
          observed_date: string | null
          provider: string | null
          reference_period: string | null
          source_active: boolean | null
          source_name: string | null
          source_permission_status: string | null
          source_url: string | null
          unit: string | null
          value: number | null
        }
        ComputedFields: never
        Relationships: []
      }
      app_radar_source_coverage: {
        Row: {
          configuration: Json | null
          coverage_id: string | null
          coverage_notes: string | null
          coverage_scope: string | null
          coverage_status: string | null
          evidence_url: string | null
          ibge_code: string | null
          last_checked_at: string | null
          last_success_at: string | null
          municipality_id: string | null
          municipality_name: string | null
          permission_status: string | null
          source_active: boolean | null
          source_category: string | null
          source_code: string | null
          source_id: string | null
          source_name: string | null
        }
        ComputedFields: never
        Relationships: []
      }
      app_source_coverage_summary: {
        Row: {
          blocked_sources: number | null
          confirmed_accessible: number | null
          mapped_or_accessible: number | null
          municipality_ibge_code: string | null
          municipality_id: string | null
          municipality_name: string | null
          not_applicable: number | null
          not_assessed: number | null
          partial_coverage: number | null
          source_coverage_items: number | null
        }
        ComputedFields: never
        Relationships: []
      }
      app_source_monitoring: {
        Row: {
          base_url: string | null
          category: string | null
          connectors_authorization_required: number | null
          connectors_planned: number | null
          connectors_ready: number | null
          connectors_total: number | null
          endpoints_enabled: number | null
          endpoints_total: number | null
          latest_run_error: string | null
          latest_run_finished_at: string | null
          latest_run_records_seen: number | null
          latest_run_started_at: string | null
          latest_run_status: string | null
          permission_status: string | null
          reliability_level: number | null
          source_active: boolean | null
          source_code: string | null
          source_id: string | null
          source_name: string | null
        }
        ComputedFields: never
        Relationships: []
      }
    }
    Functions: {
      can_manage_catalog: { Args: Record<PropertyKey, never>; Returns: boolean }
      can_read_development_document: {
        Args: { object_path: string }
        Returns: boolean
      }
      can_read_public_development_media: {
        Args: { object_path: string }
        Returns: boolean
      }
      can_submit_field_observation: {
        Args: Record<PropertyKey, never>
        Returns: boolean
      }
      collect_bcb_weekly: { Args: Record<PropertyKey, never>; Returns: Json }
      current_user_role: { Args: Record<PropertyKey, never>; Returns: string }
      is_admin: { Args: Record<PropertyKey, never>; Returns: boolean }
      is_staff: { Args: Record<PropertyKey, never>; Returns: boolean }
      verify_radar_cron_token: { Args: { p_token: string }; Returns: boolean }
    }
    Enums: {
      [_ in never]: never
    }
    CompositeTypes: {
      [_ in never]: never
    }
  }
}

type DatabaseWithoutInternals = Omit<Database, "__InternalSupabase">

type DefaultSchema = DatabaseWithoutInternals[Extract<keyof Database, "public">]

export type Tables<
  DefaultSchemaTableNameOrOptions extends
    | keyof (DefaultSchema["Tables"] & DefaultSchema["Views"])
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends (DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof (DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"] &
        DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Views"])
    : never) = never,
> = DefaultSchemaTableNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? (DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"] &
      DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Views"])[TableName] extends {
      Row: infer R
    }
    ? R
    : never
  : DefaultSchemaTableNameOrOptions extends keyof (DefaultSchema["Tables"] &
        DefaultSchema["Views"])
    ? (DefaultSchema["Tables"] &
        DefaultSchema["Views"])[DefaultSchemaTableNameOrOptions] extends {
        Row: infer R
      }
      ? R
      : never
    : never

export type TablesInsert<
  DefaultSchemaTableNameOrOptions extends
    | keyof DefaultSchema["Tables"]
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends (DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"]
    : never) = never,
> = DefaultSchemaTableNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"][TableName] extends {
      Insert: infer I
    }
    ? I
    : never
  : DefaultSchemaTableNameOrOptions extends keyof DefaultSchema["Tables"]
    ? DefaultSchema["Tables"][DefaultSchemaTableNameOrOptions] extends {
        Insert: infer I
      }
      ? I
      : never
    : never

export type TablesUpdate<
  DefaultSchemaTableNameOrOptions extends
    | keyof DefaultSchema["Tables"]
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends (DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"]
    : never) = never,
> = DefaultSchemaTableNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"][TableName] extends {
      Update: infer U
    }
    ? U
    : never
  : DefaultSchemaTableNameOrOptions extends keyof DefaultSchema["Tables"]
    ? DefaultSchema["Tables"][DefaultSchemaTableNameOrOptions] extends {
        Update: infer U
      }
      ? U
      : never
    : never

export type Enums<
  DefaultSchemaEnumNameOrOptions extends
    | keyof DefaultSchema["Enums"]
    | { schema: keyof DatabaseWithoutInternals },
  EnumName extends (DefaultSchemaEnumNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaEnumNameOrOptions["schema"]]["Enums"]
    : never) = never,
> = DefaultSchemaEnumNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[DefaultSchemaEnumNameOrOptions["schema"]]["Enums"][EnumName]
  : DefaultSchemaEnumNameOrOptions extends keyof DefaultSchema["Enums"]
    ? DefaultSchema["Enums"][DefaultSchemaEnumNameOrOptions]
    : never

export type CompositeTypes<
  PublicCompositeTypeNameOrOptions extends
    | keyof DefaultSchema["CompositeTypes"]
    | { schema: keyof DatabaseWithoutInternals },
  CompositeTypeName extends (PublicCompositeTypeNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[PublicCompositeTypeNameOrOptions["schema"]]["CompositeTypes"]
    : never) = never,
> = PublicCompositeTypeNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[PublicCompositeTypeNameOrOptions["schema"]]["CompositeTypes"][CompositeTypeName]
  : PublicCompositeTypeNameOrOptions extends keyof DefaultSchema["CompositeTypes"]
    ? DefaultSchema["CompositeTypes"][PublicCompositeTypeNameOrOptions]
    : never

export const Constants = {
  public: {
    Enums: {},
  },
} as const
