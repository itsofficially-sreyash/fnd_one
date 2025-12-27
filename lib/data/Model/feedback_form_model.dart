class FeedbackForm {
  final String name;
  final String email;
  final String phoneNumber;
  final String feedback;

  FeedbackForm(this.name, this.email, this.phoneNumber, this.feedback);

  factory FeedbackForm.fromJson(dynamic json) {
    return FeedbackForm(
      "${json["name"]}",
      "${json["email"]}",
      "${json["phoneNumber"]}",
      "${json["feedback"]}",
    );
  }

  //method to make get parameters
  Map toJson() => {
    "name": name,
    "email": email,
    "phoneNumber": phoneNumber,
    "feedback": feedback,
  };
}
