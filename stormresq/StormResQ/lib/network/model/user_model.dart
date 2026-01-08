import 'package:stormresq/network/user_preference.dart';

class UserModel {
  String? message;
  String? token;
  UserModelBody? rescuer;

  UserModel({this.token, this.message, this.rescuer});

  factory UserModel.fromJson(Map<String, dynamic> json) {
    if (!json.containsKey("token")) {
      return UserModel(
        message: json["message"],
        rescuer: json["rescuer"] != null
            ? UserModelBody.fromJson(json["rescuer"])
            : json["user"] != null
            ? UserModelBody.fromJson(json["user"])
            : null,
      );
    }

    return UserModel(
      token: json["token"],
      message: json["message"],

      rescuer: json["rescuer"] != null
          ? UserModelBody.fromJson(json["rescuer"])
          : json["user"] != null
          ? UserModelBody.fromJson(json["user"])
          : null,
    );
  }
}

class UserModelBody {
  int? id;
  String? phone;
  String? first_name;
  String? last_name;
  String? email;
  String? name;
  String? address;
  String? latitude;
  String? longitude;
  int? people_count;
  int? pets;
  int? disabled;

  UserModelBody({
    this.id,
    this.phone,
    this.first_name,
    this.last_name,
    this.email,
    this.name,
    this.address,
    this.latitude,
    this.longitude,
    this.people_count,
    this.pets,
    this.disabled,
  });

  factory UserModelBody.fromJson(Map<String, dynamic> json) => UserModelBody(
    id: json["id"],
    phone: json["phone"],
    first_name: json["first_name"],
    last_name: json["last_name"],
    email: json["email"],
    name: json["name"],
    address: json["address"],
    latitude: json["latitude"]?.toString(),
    longitude: json["longitude"]?.toString(),
    people_count: _parseInt(json["people_count"]),
    pets: _parseInt(json["pets"]),
    disabled: _parseInt(json["disabled"]),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'phone': phone,
    'first_name': first_name,
    'last_name': last_name,
    'email': email,
    'name': name,
    'address': address,
    'latitude': latitude,
    'longitude': longitude,
    'people_count': people_count,
    'pets': pets,
    'disabled': disabled,
  };

  /// helper to normalize bool/int/string → int (0 or 1)
  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is bool) return value ? 1 : 0;
    if (value is String) {
      if (value == "1" || value.toLowerCase() == "true") return 1;
      if (value == "0" || value.toLowerCase() == "false") return 0;
    }
    return null;
  }
}

class CommonModel {
  String? message;

  CommonModel({this.message});

  factory CommonModel.fromJson(Map<String, dynamic> json) =>
      CommonModel(message: json["message"]);
}



class FireBaseModel {
  String? firebase_token;

  FireBaseModel({this.firebase_token});

  factory FireBaseModel.fromJson(Map<String, dynamic> json) {

  return FireBaseModel(
    firebase_token: json["firebase_token"],

    );
  }
}