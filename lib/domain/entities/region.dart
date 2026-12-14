class Region {
  const Region({required this.code, required this.name});

  final String code;
  final String name;

  @override
  bool operator ==(Object other) => other is Region && other.code == code;

  @override
  int get hashCode => code.hashCode;
}

