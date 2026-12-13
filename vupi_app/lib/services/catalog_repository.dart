import 'package:supabase_flutter/supabase_flutter.dart';

class CatalogRepository {
  CatalogRepository(this._client);
  final SupabaseClient _client;

  Future<List<Map<String,dynamic>>> fetchDevelopments({String? search,String? neighborhood}) async {
    var query=_client.from('public_development_catalog').select();
    if(search!=null&&search.trim().isNotEmpty) query=query.ilike('name','%${search.trim()}%');
    if(neighborhood!=null&&neighborhood.trim().isNotEmpty) query=query.ilike('neighborhood','%${neighborhood.trim()}%');
    final rows=await query.order('name');
    return List<Map<String,dynamic>>.from(rows);
  }

  Future<String?> currentAccessRole() async {
    final user=_client.auth.currentUser;
    if(user==null)return null;
    final row=await _client.from('app_access_roles').select('role,is_active')
      .eq('user_id',user.id).eq('is_active',true).maybeSingle();
    return row?['role'] as String?;
  }
}
