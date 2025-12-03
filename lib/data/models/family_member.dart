class FamilyMember {
  String id;
  String name;
  String gender;
  String relation;
  String? mobile;
  String? profilePicture;
  FamilyMember? spouse;
  List<FamilyMember> children;

  FamilyMember({
    required this.id,
    required this.name,
    required this.gender,
    required this.relation,
    this.mobile,
    this.profilePicture,
    this.spouse,
    this.children = const [],
  });

  factory FamilyMember.fromJson(Map<String, dynamic> json) {
    return FamilyMember(
      id: json['id'].toString(),
      name: json['name'] ?? '',
      gender: json['gender'] ?? 'Male',
      relation: json['relation'] ?? '',
      mobile: json['mobile'],
      profilePicture: json['profilePicture'],
      spouse: json['spouse'] != null ? FamilyMember.fromJson(json['spouse']) : null,
      children: json['children'] != null
          ? (json['children'] as List).map((i) => FamilyMember.fromJson(i)).toList()
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'gender': gender,
      'relation': relation,
      'mobile': mobile,
      'profilePicture': profilePicture,
      'spouse': spouse?.toJson(),
      'children': children.map((e) => e.toJson()).toList(),
    };
  }

  // Helper to find a member by ID and update/add
  // Since we can't use state management libs, we might need helper methods on the root object
  // or a utility class to traverse and modify the tree.
}
