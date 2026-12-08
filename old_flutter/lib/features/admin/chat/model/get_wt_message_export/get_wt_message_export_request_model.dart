class GetWtMessageExportRequestModel {
  final String id;

  const GetWtMessageExportRequestModel({required this.id});

  Map<String, dynamic> toQueryParameterJson() => {'id': id};
}
