class UserProfile {
  final int id;
  final String userName;
  final String password;
  final String email;
  final String? phoneNumber;
  final int numberOfPosts;
  final DateTime createdAt;
  final String? imageUrl;
  final String? filePath;

  UserProfile({
    required this.id,
    required this.userName,
    required this.email,
    required this.phoneNumber,
    required this.numberOfPosts,
    required this.createdAt,
    this.imageUrl,
    this.filePath,
    required this.password,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json["id"],
      userName: json["username"] ?? "",
      email: json["email"] ?? "",
      phoneNumber: json["phoneNumber"] ?? "",
      numberOfPosts: json["numberOfPosts"] ?? 0,
      createdAt: DateTime.parse(
        json["createdAt"] ?? DateTime.now().toIso8601String(),
      ),
      imageUrl: json["imageUrl"] ?? "",
      filePath: json["filePath"] ?? "",
      password: json["password"] ?? "",
    );
  }

  String get shortFormattedCreatedAt {
    const months = [
      "Jan",
      "Feb",
      "Mar",
      "Apr",
      "May",
      "Jun",
      "Jul",
      "Aug",
      "Sep",
      "Oct",
      "Nov",
      "Dec",
    ];
    return "${months[createdAt.month - 1]} ${createdAt.year}";
  }

  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "username": userName,
      "email": email,
      "phoneNumber": phoneNumber,
      "numberOfPosts": numberOfPosts,
      "createdAt": createdAt.toIso8601String(),
      "imageUrl": imageUrl,
      "filePath": filePath,
      "passowrd": password
    };
  }
}
