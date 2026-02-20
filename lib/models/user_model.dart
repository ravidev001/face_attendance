class UserModel {
  final int? id;
  final String name;
  final String faceData;

  UserModel({this.id, required this.name, required this.faceData});

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'face_data': faceData,
    };
  }
}
