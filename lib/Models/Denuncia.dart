import 'dart:convert';
import 'package:ecoon_web/Models/ImagemDenuncia.dart';
import 'package:ecoon_web/Models/Residuo.dart';
import 'package:ecoon_web/Services/Config.dart';
import 'package:http/http.dart' as http;

class Denuncia {
  String idDenuncia;
  String usuarioIdUsuario;
  String nomeUsuario;
  String data;
  String dataAtendimento;
  String latitude;
  String longitude;
  String nomeLocal;
  String status;
  List<Residuo> residuos = [];
  List<ImagemDenuncia> imagesDenuncia = [];
  List<ImagemDenuncia> imagesAtendimento = [];

  Denuncia({this.idDenuncia, this.usuarioIdUsuario, this.nomeUsuario, this.data, this.dataAtendimento, this.latitude, this.longitude, this.nomeLocal, this.status, this.residuos, this.imagesDenuncia, this.imagesAtendimento});

  Denuncia.fromJson(Map<String, dynamic> json) {
    idDenuncia = json['id_denuncia'];
    usuarioIdUsuario = json['usuario_id_usuario'];
    nomeUsuario = json['nome_usuario'];
    data = json['data'];
    dataAtendimento = json['data_atendimento'];
    latitude = json['latitude'];
    longitude = json['longitude'];
    nomeLocal = json['nome_local'];
    status = json['status'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id_denuncia'] = this.idDenuncia;
    data['usuario_id_usuario'] = this.usuarioIdUsuario;
    data['nome_usuario'] = this.nomeUsuario;
    data['data'] = this.data;
    data['data_atendimento'] = this.dataAtendimento;
    data['latitude'] = this.latitude;
    data['longitude'] = this.longitude;
    data['nome_local'] = this.nomeLocal;
    data['status'] = this.status;
    return data;
  }

  //==========================================================================================
  ///
  //==========================================================================================
  static Future<List<Denuncia>> getDenuncias() async {
    List<Denuncia> denuncias = [];

    try {
      http.Response response = await http.get(Uri.parse("${baseUrl}admin/ver-todas"));
      
      json.decode(response.body).forEach((data){
        Denuncia denuncia = new Denuncia.fromJson(data);
        denuncias.add(denuncia);
      });

      return denuncias;
    } catch (error) {
      print(error);
      return [];
    }
  }

  //==========================================================================================
  ///
  //==========================================================================================
  static Future getDenunciasByIdUsuario(String id) async {
    try {
      Map<String, dynamic> body = {
        "id_usuario": "$id"
      };

      http.Response response = await http.post(Uri.parse("${baseUrl}user/ver/minhas-denuncias"), body: body);
      
      return json.decode(response.body);
    } catch (error) {
      print(error);
      return [];
    }
  }

  //==========================================================================================
  ///
  //==========================================================================================
  static Future<Denuncia> getDenunciaById(String idDenuncia, String idUsuario) async {
    Denuncia denuncia;
    try {
      Map<String, dynamic> body = {
        "id_usuario": "$idUsuario", 
        "id_denuncia": "$idDenuncia"
      };

      http.Response response = await http.post(Uri.parse("${baseUrl}user/ver/minha-denuncia"), body: body);
      
      denuncia = new Denuncia.fromJson(json.decode(response.body));
      
      return denuncia;
    } catch (error) {
      print(error);
      return denuncia;
    }
  }

  //==========================================================================================
  ///
  //==========================================================================================
  static Future<List<Residuo>> getResiduosByIdDenuncia(String idDenuncia, String idUsuario) async {
    try {
      List<Residuo> residuos = [];
      Map<String, dynamic> body = {
        "id_usuario": "$idUsuario", 
        "id_denuncia": "$idDenuncia"
      };

      http.Response response = await http.post(Uri.parse("${baseUrl}user/ver/minha-residuos"), body: body);

      json.decode(response.body).forEach((data){
        Residuo residuo = new Residuo.fromJson(data);
        residuos.add(residuo);
      });

      return residuos;
    } catch (error) {
      print(error);
      return [];
    }
  }

  //==========================================================================================
  ///
  //==========================================================================================
  static Future<List<ImagemDenuncia>> getFotosByIdDenucia(String idDenuncia, String idUsuario) async {
    try {
      List<ImagemDenuncia> images = [];
      Map<String, dynamic> body = {
        "id_usuario": "$idUsuario", 
        "id_denuncia": "$idDenuncia"
      };

      http.Response response = await http.post(Uri.parse("${baseUrl}user/ver/minha-fotos"), body: body);
      
      json.decode(response.body).forEach((data){
        ImagemDenuncia image = new ImagemDenuncia.fromJson(data);
        images.add(image);
      });

      return images;
    } catch (error) {
      print(error);
      return [];
    }
  }

  //==========================================================================================
  ///
  //==========================================================================================
  static Future<List<ImagemDenuncia>> getFotosAtendimentoByIdDenuncia(String idDenuncia, String idUsuario) async {
    try {
      List<ImagemDenuncia> images = [];
      Map<String, dynamic> body = {
        "id_usuario": "$idUsuario", 
        "id_denuncia": "$idDenuncia"
      };

      http.Response response = await http.post(Uri.parse("${baseUrl}user/ver-fotos-atendimento"), body: body);
      
      json.decode(response.body).forEach((data){
        ImagemDenuncia image = new ImagemDenuncia.fromJson(data);
        images.add(image);
      });

      return images;
    } catch (error) {
      print(error);
      return [];
    }
  }
}
