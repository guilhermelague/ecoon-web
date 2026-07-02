import 'dart:convert';
import 'package:ecoon_web/Pages/UserDescription.dart';
import 'package:ecoon_web/Services/Config.dart';
import 'package:ecoon_web/Widgets/MessageDialog.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class UsersPage extends StatefulWidget {
  @override
  _UsersPageState createState() => _UsersPageState();
}

class _UsersPageState extends State<UsersPage> {
  bool isLoading = false, hasData = false;
  int numusuarios = 0;
  int numusuariosativos = 0;
  int numusuariosbloqueados = 0;
  List<dynamic> usuarios = [];
  List<String> idusuarios = [];
  List<String> nomes = [];
  List<String> status = [];
  
  //====================================================
  // Busca todas as denuncias do usuario pelo id do usuario
  //====================================================
  Future<void> buscaUsuarios() async {
    setState(() {
      isLoading = true;
    });
    try{
      var res = await http.get(
        Uri.parse("${baseUrl}admin/ver-todos"), 
        headers: {"Content-Type": "application/json; charset=utf-8"}
      );

      usuarios = jsonDecode(res.body);
     
      if(usuarios.length == 0){
        hasData = false;
      }else{
        setState(() {
          hasData = true;
          usuarios.forEach((dado) {
            idusuarios.add(dado["id_usuario"]);
            nomes.add(dado["nome"]);  
            status.add(dado["status"]);
            
            if(dado["status"] == "Ativo"){
              numusuariosativos++;
            }else if(dado["status"] == "Bloqueado"){
              numusuariosbloqueados++;
            }
            
            numusuarios++;
            
          });
        });
      }

      setState(() {
        isLoading = false;
      });
    }catch(e){
      print(e);
      MessageDialog.showMessageDialog("Erro", "Falha ao buscar os dados", MessageDialog.ERROR, context);
    }
  }

  void clearData(){
    numusuarios = 0;
    numusuariosativos = 0;
    numusuariosbloqueados = 0;
    usuarios.clear();
    idusuarios.clear();
    nomes.clear();
    status.clear();
  }

  @override
  void initState() {
    buscaUsuarios();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xff075E54),
      appBar: AppBar(
        title: Text("Usuários"),
        centerTitle: true,
      ),
      body: isLoading 
        ? Center(
            child: CircularProgressIndicator(),
          )
        : hasData
        ? ListView.builder(
            itemCount: idusuarios.length,
            itemBuilder: (BuildContext ctxt, int index) {
              return new Padding(
                padding: EdgeInsets.all(10),
                child: Column(
                  children: <Widget>[
                    ListTile(
                      onTap: () async {
                        var result = await Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => UserDescription(idusuario: idusuarios[index]))
                        );
                        if(result == true){
                          clearData();
                          buscaUsuarios();
                        }else{
                          clearData();
                          buscaUsuarios();
                        }
                      },
                      title: Text(this.idusuarios[index], style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), 
                      subtitle: Text(this.nomes[index], style: TextStyle(color: Colors.white)),
                      trailing: this.status[index] == "Ativo" ?
                        Text(this.status[index], style: TextStyle(color: Colors.greenAccent)) 
                        :
                        Text(this.status[index], style: TextStyle(color: Colors.redAccent))
                    ),
                    Divider()
                  ],
                )
              ); 
            }
          )
        : Center(
            child: Text("Não existem usuários.", style: TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
          ),
      bottomNavigationBar: Container(
        height: 70,
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: Colors.green.shade800,
              width: 1
            )
          )
        ),
        padding: EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text("$numusuarios usuarios cadastrados", style: TextStyle(color: Colors.white)),
            Text("$numusuariosbloqueados usuarios bloqueados", style: TextStyle(color: Colors.white)),
            Text("$numusuariosativos usuarios ativos", style: TextStyle(color: Colors.white)),
          ],
        )
      )
    );
  }
}