class Residuo {
  String tipo;

  Residuo({this.tipo});

  Residuo.fromJson(Map<String, dynamic> json) {
    tipo = json['tipo'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['tipo'] = this.tipo;
    return data;
  }
}