import 'package:ecoon_web/Models/Usuario.dart';
import 'package:ecoon_web/Services/Config.dart';
import 'package:ecoon_web/Widgets/MessageDialog.dart';
import 'package:ecoon_web/Widgets/OutlineTextField.dart';
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_masked_text/flutter_masked_text.dart';

class LoginAdmin extends StatefulWidget {
  @override
  _LoginAdminState createState() => _LoginAdminState();
}

class _LoginAdminState extends State<LoginAdmin> {
  MaskedTextController _cpfController = MaskedTextController(mask: "000.000.000-00");
  TextEditingController _senhaController = TextEditingController();
  bool isLoading = false;

  //========================================================
  //
  //========================================================
  Future<void> logar(String cpf, String senha, BuildContext context) async {
    if(cpf.isEmpty || senha.isEmpty){
      MessageDialog.showMessageDialog("Atenção!", "Voce precisa preencher os campos de CPF e senha para poder logar.", MessageDialog.WARNING, context);
    }else{
      setState((){
        isLoading = true;
      });

      print(cpf);
      await http.post(
        Uri.parse("${baseUrl}admin/login"),
        body: {"cpf": "$cpf", "senha": "$senha"}
      ).then((res){
        var resposta = json.decode(res.body);
        print("\nRESPOSTA: $resposta\n");
        if(resposta["erro"] != null){
          setState((){
            isLoading = false;
          });
          MessageDialog.showMessageDialog("Erro", resposta["erro"], MessageDialog.ERROR, context);
        }else{
          if(resposta["tipo"] == "admin"){
            Usuario usuario = new Usuario.fromJson(resposta);
            usuario.setStorage();
            Navigator.of(context).pushNamedAndRemoveUntil('/Principal', ModalRoute.withName(''));
          }else{
            setState((){
              isLoading = false;
            });
            MessageDialog.showMessageDialog("Erro", "Você não tem permisão de administrador", MessageDialog.ERROR, context);
          }
        }
      }).catchError((onError){
        print(onError);
        setState((){
          isLoading = false;
        });
        MessageDialog.showMessageDialog("Erro", "Falha no login", MessageDialog.ERROR, context);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: verdeWhats,
      appBar: AppBar(
        title: Text("Login"),
        centerTitle: true,
      ),
      body: isLoading 
        ? Center(
            child: CircularProgressIndicator(),
          )
        : Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            OutlineTextField(
              controller: _cpfController,
              maxLength: 15,
              labelText: "Digite seu CPF",
              keyboardType: TextInputType.number
            ),
            Padding(
              padding: EdgeInsets.symmetric(vertical: 10),
            ),
            OutlineTextField(
              controller: _senhaController,
              maxLength: 15,
              labelText: "Digite sua senha",
              obscureText: true,
              keyboardType: TextInputType.text
            ),
            Divider(color: Colors.transparent),
            ButtonTheme(
              height: 60.0,
              minWidth: 500,
              child: RaisedButton(
                onPressed: () => {
                  logar(_cpfController.text, _senhaController.text, context)
                },
                color: Colors.white,
                child: Text(
                  "ENTRAR",
                  style: TextStyle(color: new Color(0xff075E54)),
                ),
                shape: new RoundedRectangleBorder(borderRadius: new BorderRadius.circular(30)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}