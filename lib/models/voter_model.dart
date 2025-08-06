// lib/models/voter_model.dart

class Voter {
  final String id;
  final String name;
  final int age;
  final String gender;
  final String voterId;
  final String village;
  final String taluka;
  final String address;
  final String boothInfo;
  final String partNo;
  final String srn;
  bool hasVoted; // This will handle the 'ticked' status

  Voter({
    required this.id,
    required this.name,
    required this.age,
    required this.gender,
    required this.voterId,
    required this.village,
    required this.taluka,
    required this.address,
    required this.boothInfo,
    required this.partNo,
    required this.srn,
    this.hasVoted = false,
  });

  factory Voter.fromJson(Map<String, dynamic> json) {
    return Voter(
      id: json['id'],
      name: json['name'],
      age: json['age'],
      gender: json['gender'],
      voterId: json['voterId'],
      village: json['village'],
      taluka: json['taluka'],
      address: json['address'],
      boothInfo: json['boothInfo'],
      partNo: json['partNo'],
      srn: json['srn'],
      hasVoted: json['hasVoted'] ?? false,
    );
  }
}