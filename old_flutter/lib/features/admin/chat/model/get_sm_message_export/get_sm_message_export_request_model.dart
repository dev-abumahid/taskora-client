class GetSmMessageExportRequestModel {
  final String id;

  const GetSmMessageExportRequestModel({required this.id});

  Map<String, dynamic> toQueryParameterJson() => {'id': id};
}
