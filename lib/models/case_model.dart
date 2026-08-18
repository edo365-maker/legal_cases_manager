class CaseModel {
  final int? id;
  final String caseNumber;
  final int caseYear;
  final int? clientId;
  final String court;
  final String department;
  final String caseType;
  final String status;
  final String opponent;
  final String lawyer;
  final String openingDate;
  final String notes;
  final String createdAt;

  CaseModel({
    this.id,
    required this.caseNumber,
    required this.caseYear,
    this.clientId,
    required this.court,
    required this.department,
    required this.caseType,
    required this.status,
    required this.opponent,
    required this.lawyer,
    required this.openingDate,
    required this.notes,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'case_number': caseNumber,
      'case_year': caseYear,
      'client_id': clientId,
      'court': court,
      'department': department,
      'case_type': caseType,
      'status': status,
      'opponent': opponent,
      'lawyer': lawyer,
      'opening_date': openingDate,
      'notes': notes,
      'created_at': createdAt,
    };
  }

  factory CaseModel.fromMap(Map<String, dynamic> map) {
    return CaseModel(
      id: map['id'],
      caseNumber: map['case_number'],
      caseYear: map['case_year'],
      clientId: map['client_id'],
      court: map['court'] ?? '',
      department: map['department'] ?? '',
      caseType: map['case_type'] ?? '',
      status: map['status'] ?? '',
      opponent: map['opponent'] ?? '',
      lawyer: map['lawyer'] ?? '',
      openingDate: map['opening_date'] ?? '',
      notes: map['notes'] ?? '',
      createdAt: map['created_at'],
    );
  }
}
