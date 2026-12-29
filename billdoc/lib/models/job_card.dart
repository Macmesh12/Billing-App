class JobCard {
  final String date;
  final String orderNumber;
  final String clientName;
  final String workFile;
  final List<String> workTypes;
  final String detailedDescription;

  const JobCard({
    this.date = '',
    this.orderNumber = '',
    this.clientName = '',
    this.workFile = '',
    this.workTypes = const [],
    this.detailedDescription = '',
  });

  JobCard copyWith({
    String? date,
    String? orderNumber,
    String? clientName,
    String? workFile,
    List<String>? workTypes,
    String? detailedDescription,
  }) {
    return JobCard(
      date: date ?? this.date,
      orderNumber: orderNumber ?? this.orderNumber,
      clientName: clientName ?? this.clientName,
      workFile: workFile ?? this.workFile,
      workTypes: workTypes ?? this.workTypes,
      detailedDescription: detailedDescription ?? this.detailedDescription,
    );
  }
}
