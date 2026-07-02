import 'dart:convert';
import 'package:ecoon_web/Services/Config.dart';
import 'package:ecoon_web/Widgets/MessageDialog.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class UserDescription extends StatefulWidget {
  final String idusuario;
  
  UserDescription({Key key, this.idusuario}) : super(key: key);

  @override
  _UserDescriptionState createState() => _UserDescriptionState();
}

class _UserDescriptionState extends State<UserDescription> {
  bool isLoading = true;
  String idusuario;
  String nome;
  String cpf;
  String datacadastro;
  String dataatualizacao;
  String status;

  //====================================================
  // Busca todas as denuncias do usuario pelo id do usuario
  //====================================================
  Future<void> buscaUsuario(String idusuario, BuildContext context) async {
    http.post(
      Uri.parse("${baseUrl}admin/ver-usuario"), 
      body: {"id_usuario": "$idusuario"}
    ).then((res){
      var resposta = json.decode(res.body);
      if(resposta["erro"] != null){
        MessageDialog.showMessageDialog("Erro", resposta["erro"], MessageDialog.ERROR, context);
      }else{
        setState((){
          nome = resposta["nome"];
          cpf = resposta["cpf"];
          datacadastro = resposta["data_cadastro"];
          dataatualizacao = resposta["data_atualizacao"];
          status = resposta["status"];
          isLoading = false;
        });        
      }
      
    }).catchError((onError){
      setState(() {
        isLoading = false;
      });
      print("ERRO: $onError");
      MessageDialog.showMessageDialog("Erro", "Falha ao buscar os dados da denuncia", MessageDialog.ERROR, context);
    });    
  }

  //====================================================
  //
  //====================================================
  Future<void> bloquearOuDesbloquearUsuario() async {
    http.post(
      Uri.parse("${baseUrl}admin/bloquear-usuario"),
      body: {"id_usuario": "${widget.idusuario}"}
    ).then((res){
      var resposta = json.decode(res.body);

      if(resposta["erro"] != null){
        MessageDialog.showMessageDialog("Erro", resposta["erro"], MessageDialog.ERROR, context);
      }else if(resposta["bloqueado"] == "Sim"){
        MessageDialog.showMessageDialog("Sucesso", "Este usuário está bloqueado e não poderá mais realizar denúncias no aplicativo.", MessageDialog.SUCCESS, context);
        setState(() {
          status = "Bloqueado";
        });          
      }else{
        MessageDialog.showMessageDialog("Sucesso", "Este usuário está desbloqueado e poderá continuar utilizando o aplicativo.", MessageDialog.SUCCESS, context);        
        setState(() {
          status = "Ativo";
        });          
      }
    }).catchError((onError){
      print("ERRO: $onError");
      MessageDialog.showMessageDialog("Erro", "Falha ao bloquear o usuário", MessageDialog.ERROR, context);
    }); 
  }

  //====================================================
  //
  //====================================================
  Widget buttonBlock(String title, Color color){
    return Container(
      height: 70,
      child: Padding(
        padding: EdgeInsets.only(left: 10, right: 10, bottom: 10),
        child: ButtonTheme(
          height: 50.0,
          minWidth: double.maxFinite,
          child: RaisedButton(
            onPressed: () => bloquearOuDesbloquearUsuario(),
            color: color,
            child: Text(title, style: TextStyle(color: Colors.white)),
            shape: new RoundedRectangleBorder(borderRadius: new BorderRadius.circular(30)),
          ),
        ),
      ),
    );
  }

  Future<bool> onWillPop() async {
    return true;
  }

  @override
  void initState() {
    buscaUsuario(widget.idusuario, context);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: onWillPop,
      child: Scaffold(
        backgroundColor: Color(0xff075E54),
        appBar: new AppBar(
          title: new Text("Descrição do usuário: " + widget.idusuario),
          centerTitle: true,
        ),
        body: isLoading ? 
        Center(
          child: CircularProgressIndicator(),
        )
        : 
        Padding(
          padding: EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Text("ID:", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                  SizedBox(width: 10),
                  Text(widget.idusuario, style: TextStyle(color: Colors.white, fontSize: 20))
                ],
              ),
              Divider(color: Colors.transparent),
              Row(
                children: <Widget>[
                  Text("Nome:", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                  SizedBox(width: 10),
                  Text(nome, style: TextStyle(color: Colors.white, fontSize: 20))
                ],
              ),
              Divider(color: Colors.transparent),
              Row(
                children: <Widget>[
                  Text("CPF:", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                  SizedBox(width: 10),
                  Text(cpf, style: TextStyle(color: Colors.white, fontSize: 20))   
                ],
              ),
              Divider(color: Colors.transparent),
              Row(
                children: <Widget>[
                  Text("Cadastrado em:", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                  SizedBox(width: 10),
                  Text(datacadastro, style: TextStyle(color: Colors.white, fontSize: 20))
                ],
              ),
              Divider(color: Colors.transparent),
              Row(
                children: <Widget>[
                  Text("Atualizado em:", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                  SizedBox(width: 10),
                  Text(dataatualizacao, style: TextStyle(color: Colors.white, fontSize: 20))    
                ],
              ),
              Divider(color: Colors.transparent),
              Row(
                children: <Widget>[
                  Text("Status:", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                  SizedBox(width: 10),
                  Text(status, style: TextStyle(color: Colors.white, fontSize: 20))
                ],
              ),
            ],
          ),
        ),
        bottomNavigationBar: status == "Ativo" ?
          buttonBlock("Bloquear", Colors.red)
        :
          buttonBlock("Desbloquear", Colors.green)
      ),
    );
  }
}