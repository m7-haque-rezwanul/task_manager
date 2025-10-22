class UserModel{
  final String id;
  final String email;
  final String firstname;
  final String lastname;
  final String mobile;
  final String photo;

  String get fullName{
    return' $firstname $lastname' ;
  }

  UserModel( {
    required this.id,
    required this.email,
    required this.firstname,
    required this.lastname,
    required this.mobile,
    this.photo='',});

  factory UserModel.fromJson(Map<String,dynamic>jsonData){
    return UserModel(
        id: (jsonData['_id'] ?? jsonData['id'] ?? '').toString(),
        email: jsonData['email'] as String? ?? '',
        firstname: jsonData['firstname'] as String? ?? '',
        lastname: jsonData['lastname'] as String? ?? '',
        mobile: jsonData['mobile']as String? ?? '',
      photo: (jsonData['photo'] ?? '').toString(),
    );
  }
  Map<String,dynamic>toJson(){
    return{
      '_id':id,
      'email':email,
      'firstname':firstname,
      'lastname':lastname,
      'mobile':mobile,
      'photo': photo,
    };
  }
}
// Body: {"status":"success","data":{"_id":"68d32ad3b4f34e7d4b4294f2","email":"abir7@gmail.com","firstName":"abir","lastName":"md","mobile":"07881284539","createdDate":"2025-07-16T06:07:55.534Z"},"token":"eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJleHAiOjE3NTg4MDE3MjgsImRhdGEiOiJhYmlyN0BnbWFpbC5jb20iLCJpYXQiOjE3NTg3MTUzMjl9.6Hpdg38Hxnq-VbEWnHYu_r9xP7VS9aOeKBJg0TsYgzw"}