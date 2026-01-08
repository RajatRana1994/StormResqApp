import 'package:stormresq/network/user_preference.dart';

class RescuesModel {
  List<RescuesModelBody>? rescues;

  RescuesModel({this.rescues});


  factory RescuesModel.fromJson(Map<String, dynamic> json) {
    final list = json["rescues"] ?? json["evacuees"] ?? json["data"] ?? json['requests'];

    return RescuesModel(
      rescues: list != null
          ? List<RescuesModelBody>.from(
          list.map((x) => RescuesModelBody.fromJson(x)))
          : [],
    );
  }
}
class RescuesModelBody {
  int? id;
  String? phone;
  int? people_count;
  String? situation;
  int? needs_pet;
  int? needs_disabled;
  String? latitude;
  String? longitude;
  String? created_at;
  String? status;
  String? address;
  String? request_for;
  int? rescuer_id;

  RescuesModelBody({
    this.id,
    this.phone,
    this.people_count,
    this.situation,
    this.needs_pet,
    this.needs_disabled,
    this.latitude,
    this.longitude,
    this.created_at,
    this.status,
    this.address,
    this.request_for,
    this.rescuer_id,
  });

  factory RescuesModelBody.fromJson(Map<String, dynamic> json) =>
      RescuesModelBody(
        id: json["id"],
        phone: json["phone"],
        people_count: json["people_count"],
        situation: json["situation"],
        needs_pet: json["needs_pet"],
        needs_disabled: json["needs_disabled"],
        latitude: json["latitude"],
        longitude: json["longitude"],
        created_at: json["created_at"],
        status: json["status"],
        address: json["address"],
        request_for: json["request_for"],
        rescuer_id: json["rescuer_id"],
      );

  Map<String, dynamic> toJson() => {
    'id': id,
    'phone': phone,
    'people_count': people_count,
    'situation': situation,
    'needs_pet': needs_pet,
    'needs_disabled': needs_disabled,
    'latitude': latitude,
    'longitude': longitude,
    'created_at': created_at,
    'status': status,
    'address': address,
    'request_for': request_for,
    'rescuer_id': rescuer_id
  };
}


class RescuesDashBoardModel {
  int? assignedRescues;
  int? completedRescues;
  int? cancelledRescues;

  RescuesDashBoardModel({
    this.assignedRescues,
    this.completedRescues,
    this.cancelledRescues,
  });

  factory RescuesDashBoardModel.fromJson(Map<String, dynamic> json) =>
      RescuesDashBoardModel(
        assignedRescues: json["assigned_rescues"],
        completedRescues: json["completed_rescues"],
        cancelledRescues: json["cancelled_rescues"],
      );

  Map<String, dynamic> toJson() => {
    'assigned_rescues': assignedRescues,
    'completed_rescues': completedRescues,
    'cancelled_rescues': cancelledRescues,
  };
}

