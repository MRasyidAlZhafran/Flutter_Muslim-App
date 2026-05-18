class Profile {
  final String username;
  final int totalPoint;
  final String? avatarUrl;

  Profile({required this.username, required this.totalPoint, this.avatarUrl});

  factory Profile.fromJson(Map<String, dynamic> json) {
    return Profile(
      username: json['username'],
      totalPoint: json['total_point'],
      avatarUrl: json['avatar_url'],
    );
  }
}