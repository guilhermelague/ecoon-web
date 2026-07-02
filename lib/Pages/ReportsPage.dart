import 'package:ecoon_web/Models/Denuncia.dart';
import 'package:ecoon_web/Pages/ReportDescription.dart';
import 'package:ecoon_web/Widgets/MessageDialog.dart';
import 'package:flutter/material.dart';

class ReportsPage extends StatefulWidget {
  @override
  _ReportsPageState createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  bool _isLoading = true;
  int _totalDenuncias = 0;
  int _totalDenunciasAtendidas = 0;
  int _totalDenunciasEmAberto = 0;
  List<Denuncia> _denuncias = [];

  //====================================================
  /// Busca todas as denuncias
  //====================================================
  Future<void> buscaDenuncias() async {
    setState(() => _isLoading = true);

    _denuncias = await Denuncia.getDenuncias();

    _denuncias.forEach((denuncia) {
      if(denuncia.status == "Atendida"){
        _totalDenunciasAtendidas++;
      }else if(denuncia.status == "Em aberto"){
        _totalDenunciasEmAberto++;
      }
      _totalDenuncias++;
    });

    setState(() => _isLoading = false);
  }

  //====================================================
  /// Busca todas as denuncias
  //====================================================
  void clearData(){
    _denuncias.clear();
    _totalDenuncias = 0;
    _totalDenunciasAtendidas = 0;
    _totalDenunciasEmAberto = 0;
  }

  @override
  void initState() {
    super.initState();
    buscaDenuncias();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xff075E54),
      appBar: AppBar(
        title: Text("Denuncias"),
        centerTitle: true,
      ),
      body: _isLoading 
        ? Center(
            child: CircularProgressIndicator(),
          )
        : _denuncias.length > 0
        ? Scrollbar(
          child: ListView.separated(
            itemCount: _denuncias.length,
            itemBuilder: (BuildContext ctxt, int index) {
              return ListTile(
                onTap: () async {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => ReportDescription(iddenuncia: _denuncias[index].idDenuncia, idusuario: _denuncias[index].usuarioIdUsuario)),
                  );
                  if(result == null){
                    clearData();
                    buscaDenuncias();
                  }else{
                    clearData();
                    buscaDenuncias();
                    MessageDialog.showMessageDialog("Sucesso!", result, MessageDialog.SUCCESS, context);
                  }
                },
                title: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: <Widget>[
                    Text(_denuncias[index].data, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    Text(_denuncias[index].nomeUsuario, style: TextStyle(color: Colors.white)),
                  ],
                ), 
                subtitle: Text(_denuncias[index].nomeLocal, style: TextStyle(color: Colors.white)),
                trailing:  Padding(
                  padding: EdgeInsets.only(top: 30, bottom: 0),
                  child: Text(_denuncias[index].status, style: TextStyle(color: _denuncias[index].status == "Atendida" ? Colors.greenAccent : _denuncias[index].status == "Falsa" ? Colors.redAccent : Colors.yellowAccent)),
                )
              ); 
            },
            separatorBuilder: (BuildContext context, int index) {
              return Divider(
                height: 5,
                color: Colors.white,
              );
            }
          ),
        )
        : 
        Center(
          child: Text("Não existem denúncias.", style: TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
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
            Text("$_totalDenuncias denúncias cadastradas", style: TextStyle(color: Colors.white)),
            Text("$_totalDenunciasAtendidas denúncias atendidas", style: TextStyle(color: Colors.white)),
            Text("$_totalDenunciasEmAberto denúncias em aberto", style: TextStyle(color: Colors.white)),
          ],
        )
      )
    );
  }
}