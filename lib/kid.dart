class Kid {
  int? id;
  String name;
  int age;
  String photo;

  Kid({
    this.id,
    required this.name,
    required this.age,
    required this.photo,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'age': age,
      'photo': photo,
    };
  }

  factory Kid.fromMap(Map<String, dynamic> map) {
    return Kid(
      id: map['id'],
      name: map['name'],
      age: map['age'],
      photo: map['photo'],
    );
  }
}