import 'package:dio/dio.dart';import 'auth_admin_endpoints.dart';import 'models/admin_record.dart';
class AuthAdminApi {
 AuthAdminApi({required Dio dio,AuthAdminEndpoints endpoints=const AuthAdminEndpoints()}):_dio=dio,_e=endpoints;
 final Dio _dio;final AuthAdminEndpoints _e;
 String path(String r)=>switch(r){'applications'=>_e.applications,'tenants'=>_e.tenants,'clients'=>_e.clients,'users'=>_e.users,
 'memberships'=>_e.memberships,'roles'=>_e.roles,'permissions'=>_e.permissions,'sso-connections'=>_e.ssoConnections,
 'mfa-policies'=>_e.mfaPolicies,'audit-events'=>_e.auditEvents,_=>throw ArgumentError('Unknown resource $r')};
 Future<List<AdminRecord>> list(String r) async {final x=(await _dio.get(path(r))).data;final List a=x is List?x:(x['data'] as List? ??const[]);return a.map((v)=>AdminRecord.fromJson(Map<String,dynamic>.from(v as Map))).toList();}
 Map<String,dynamic> _unwrap(dynamic d)=>Map<String,dynamic>.from(d is Map&&d['data'] is Map?d['data'] as Map:d as Map);
 Future<AdminRecord> create(String r,Map<String,dynamic> p) async=>AdminRecord.fromJson(_unwrap((await _dio.post(path(r),data:p)).data));
 Future<AdminRecord> update(String r,String id,Map<String,dynamic> p) async=>AdminRecord.fromJson(_unwrap((await _dio.patch('${path(r)}/$id',data:p)).data));
 Future<void> delete(String r,String id) async{await _dio.delete('${path(r)}/$id');}
 Future<void> setClientTenants(String clientId,Set<String> tenantIds) async {await _dio.put(_e.clientTenants(clientId),data:{'tenant_ids':tenantIds.toList()});}
}
