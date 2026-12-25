// To parse this JSON data, do
//
//     final paymentMethodModel = paymentMethodModelFromJson(jsonString);

import 'dart:convert';

PaymentMethodModel paymentMethodModelFromJson(String str) =>
    PaymentMethodModel.fromJson(json.decode(str));

String paymentMethodModelToJson(PaymentMethodModel data) =>
    json.encode(data.toJson());

class PaymentMethodModel {
  List<Datum>? data;

  PaymentMethodModel({
    this.data,
  });

  PaymentMethodModel copyWith({
    List<Datum>? data,
  }) =>
      PaymentMethodModel(
        data: data ?? this.data,
      );

  factory PaymentMethodModel.fromJson(Map<String, dynamic> json) =>
      PaymentMethodModel(
        data: json["data"] == null
            ? []
            : List<Datum>.from(json["data"]!.map((x) => Datum.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "data": data == null
            ? []
            : List<dynamic>.from(data!.map((x) => x.toJson())),
      };
}

class Datum {
  int? id;
  String? manualMethodId;
  bool isManual;
  String? provider;
  String? name;
  String? slug;
  int? status;
  String? image;
  String? accountType;
  String? accountNumber;
  String? instruction;

  Datum({
    this.id,
    this.manualMethodId,
    this.isManual = false,
    this.provider,
    this.name,
    this.slug,
    this.status,
    this.image,
    this.accountType,
    this.accountNumber,
    this.instruction,
  });

  Datum copyWith({
    int? id,
    String? manualMethodId,
    bool? isManual,
    String? provider,
    String? name,
    String? slug,
    int? status,
    String? image,
    String? accountType,
    String? accountNumber,
    String? instruction,
  }) =>
      Datum(
        id: id ?? this.id,
        manualMethodId: manualMethodId ?? this.manualMethodId,
        isManual: isManual ?? this.isManual,
        provider: provider ?? this.provider,
        name: name ?? this.name,
        slug: slug ?? this.slug,
        status: status ?? this.status,
        image: image ?? this.image,
        accountType: accountType ?? this.accountType,
        accountNumber: accountNumber ?? this.accountNumber,
        instruction: instruction ?? this.instruction,
      );

  factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        id: json["id"],
        manualMethodId: json["manual_method_id"]?.toString(),
        isManual: json["is_manual"] == true ||
            (json["slug"]?.toString().toLowerCase() == "manual"),
        provider: json["provider"]?.toString(),
        name: json["name"]?.toString(),
        slug: json["slug"]?.toString(),
        status: json["status"],
        image: json["image"]?.toString(),
        accountType: json["account_type"]?.toString(),
        accountNumber: (json["account_number"] ??
                json["manual_account_number"])
            ?.toString(),
        instruction:
            (json["instruction"] ?? json["manual_instruction"])?.toString(),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "manual_method_id": manualMethodId,
        "is_manual": isManual,
        "provider": provider,
        "name": name,
        "slug": slug,
        "status": status,
        "image": image,
        "account_type": accountType,
        "account_number": accountNumber,
        "instruction": instruction,
      };
}
