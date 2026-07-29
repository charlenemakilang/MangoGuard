class ScanHistory {
  final String id;
  final String imagePath;
  final String scanType; // 'leaf' or 'fruit'
  final String result;
  final String severity;
  final DateTime scanDate;
  final String? notes;

  ScanHistory({
    required this.id,
    required this.imagePath,
    required this.scanType,
    required this.result,
    required this.severity,
    required this.scanDate,
    this.notes,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'imagePath': imagePath,
      'scanType': scanType,
      'result': result,
      'severity': severity,
      'scanDate': scanDate.toIso8601String(),
      'notes': notes,
    };
  }

  factory ScanHistory.fromJson(Map<String, dynamic> json) {
    return ScanHistory(
      id: json['id'],
      imagePath: json['imagePath'],
      scanType: json['scanType'],
      result: json['result'],
      severity: json['severity'],
      scanDate: DateTime.parse(json['scanDate']),
      notes: json['notes'],
    );
  }
}