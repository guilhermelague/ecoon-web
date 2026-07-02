import 'dart:convert';
import 'package:ecoon_web/Services/Config.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class Usuario {
  String idusuario;
  String nome;
  String cpf;
  String senha;
  String tipo;

  Usuario({this.idusuario, this.nome, this.cpf, this.senha, this.tipo});

  Usuario.fromJson(Map<String, dynamic> json) {
    this.idusuario = json['id_usuario'].toString();
    this.nome = json['nome'];
    this.cpf = json['cpf'];
    this.senha = json['senha'];
    this.tipo = json['tipo'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id_usuario'] = this.idusuario;
    data['nome'] = this.nome;
    data['cpf'] = this.cpf;
    data['senha'] = this.senha;
    data['tipo'] = this.tipo;
    return data;
  }

  //==================================================================
  /// salva os dados do usuario localmente
  //==================================================================
  Future setStorage() async {
    
    Map<String, dynamic> map = this.toJson();
    List<String> value = [], key = [];
    
    map.forEach((k, v) {
      key.add(k);
      value.add(v);
    });
    
    SharedPreferences prefs = await SharedPreferences.getInstance();
    
    await prefs.setStringList('userKey', key);
    await prefs.setStringList('userValue', value);
    
  }

  //==================================================================
  /// pega os dados do usuario localmente
  //==================================================================
  static Future<Usuario> getStorage() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    List<String> key = prefs.getStringList('userKey');
    List<String> value = prefs.getStringList('userValue');

    Map map = {};
    
    if(key == null){
      return null;
    }else{
      for(int i = 0; i < key.length; i++) {
        map.addAll({key[i]: value[i]});
      }

      return new Usuario.fromJson(Map<String, dynamic>.from(map));
    }
  }

  //==================================================================
  /// Limpa os dados do usuario
  //==================================================================
  static Future clearStorage() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  //==================================================================
  /// 
  //==================================================================
  static Future verificarCPF(String cpf) async {
    try {
      Map<String, dynamic> body = {
        "cpf": "$cpf"
      };

      http.Response response = await http.post(Uri.parse("${baseUrl}user/verificar-cpf"), body: body);
      return json.decode(response.body);
    } catch (error) {
      print(error);
      return {};
    }
  }

  //==================================================================
  /// 
  //==================================================================
  static Future cadastrar(String nome, String cpf, String senha) async {
    try {
      Map<String, dynamic> body = {
        "nome": "$nome", 
        "cpf": "$cpf", 
        "senha": "$senha"
      };

      http.Response response = await http.post(Uri.parse("${baseUrl}user/cadastrar-usuario"),  body: body);
      return json.decode(response.body);
    } catch (error) {
      print(error);
      return {};
    }
  }

  //==================================================================
  /// 
  //==================================================================
  static Future logar(String cpf, String senha) async {
    try {
      Map<String, dynamic> body = {
        "cpf": "$cpf", 
        "senha": "$senha"
      };

      http.Response response = await http.post(Uri.parse("${baseUrl}user/login"), body: body);
      return json.decode(response.body);
    } catch (error) {
      print(error);
      return {};
    }
  }
}