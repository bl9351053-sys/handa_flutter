class Program {
  final int? id;
  final String code;
  final String description;

  Program({this.id, required this.code, required this.description});

  factory Program.fromJson(Map<String, dynamic> json){
    return Program(
    id: json['id'],
    code: json['code'],
    description: json['description'],
    );
  }
  
    Map<String, dynamic> toJson() => {
      'code': code,
      'description': description,
    };

}