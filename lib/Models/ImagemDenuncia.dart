class ImagemDenuncia {
  String imagem64;

  ImagemDenuncia({this.imagem64});

  ImagemDenuncia.fromJson(Map<String, dynamic> json) {
    imagem64 = json['imagem64'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['imagem64'] = this.imagem64;
    return data;
  }
}