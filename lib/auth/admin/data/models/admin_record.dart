class AdminRecord {
 const AdminRecord({required this.id,required this.data});final String id;final Map<String,dynamic> data;
 String get title=>(data['name']??data['display_name']??data['client_id']??data['email']??id).toString();
 factory AdminRecord.fromJson(Map<String,dynamic> j){final id=(j['id']??j['application_id']??j['tenant_id']??j['client_id']??j['user_id']??j['role_id']??'').toString();return AdminRecord(id:id,data:j);}
}
