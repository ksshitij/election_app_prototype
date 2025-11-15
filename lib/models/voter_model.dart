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
  final String partNo; // Corresponds to 'List No'
  final String srn;
  String phoneNumber;  // Corresponds to 'Mobile No.'
  String phoneNumber2; // Corresponds to 'Mobile No 2'
  final String group;        // Corresponds to 'Group'
  bool hasVoted;
  bool isPaid;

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
    required this.phoneNumber,
    required this.phoneNumber2,
    required this.group,
    this.hasVoted = false,
    this.isPaid = false,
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
      phoneNumber: json['phoneNumber'],
      phoneNumber2: json['phoneNumber2'],
      group: json['group'],
      hasVoted: json['hasVoted'] ?? false,
      isPaid: json['isPaid'] ?? false,
    );
  }
}