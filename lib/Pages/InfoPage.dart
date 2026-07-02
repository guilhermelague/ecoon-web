import 'package:flutter/material.dart';

class InfoPage extends StatefulWidget {
  @override
  _InfoPageState createState() => _InfoPageState();
}

class _InfoPageState extends State<InfoPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: new Color(0xff075E54),
      appBar: new AppBar(
        title: new Text("Sobre"),
        backgroundColor: Color(0xff075E54),
      ),
      body: Column(
        children: <Widget>[
          Padding(
            padding: EdgeInsets.all(10),
            child: Center(
              child: Padding(
                padding: EdgeInsets.all(10),
                child: Image.asset(
                  "assets/uergs_logo_branco.png",
                  height: 200,
                )
              )
            )
          ),
          Padding(
            padding: EdgeInsets.only(top: 20),
            child: Text("Desenvolvimento:", textAlign: TextAlign.left, style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
          ),
          Padding(
            padding: EdgeInsets.all(10),
              child: Text(
              "Este aplicativo foi desenvolvido na Universidade Estadual do Rio Grande do Sul, uma parceria entre os cursos de Engenharia de computação e Gestão ambiental.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                color: Colors.white,
              )
            ),
          ),
          Padding(
            padding: EdgeInsets.only(top: 30),
            child: Text("Objetivo:", textAlign: TextAlign.left, style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
          ),
          Padding(
            padding: EdgeInsets.only(left: 10, top: 10, right: 10, bottom: 10),
            child: Text(
              "Este aplicativo tem como objetivo monitorar pontos inadequados de descartes de resíduos.",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
              )
            ),
          ),
          Padding(
            padding: EdgeInsets.only(left: 10, top: 30, right: 10),
            child: Text("Versão: 1.1.2", textAlign: TextAlign.left, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      )
    );
  }
}