import 'package:ecoon_web/Services/Config.dart';
import 'package:flutter/material.dart';


class MessageDialog{
  static const int ERROR = 0;
  static const int SUCCESS = 1;
  static const int WARNING = 2;
  static const int NORMAL = 3;

  static Map<int, Color> _typeColor = {
    ERROR: Colors.red,
    SUCCESS: Colors.green,
    WARNING: Colors.amber,
  };

  //========================================================
  /// Metodo para criar uma caixa de dialogo
  //========================================================
  static Future showMessageDialog(String title, String message, int type, BuildContext context) {
    try {
      return showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            backgroundColor: branco,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(20))
            ),
            title: Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _typeColor[type],
                fontSize: 20,
                fontWeight: FontWeight.bold
              ),
            ),
            content: Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: cinzaEscuro,
                fontSize: 15
              ),
            ),
            actions: <Widget>[
              FlatButton(
                child: Text(
                  "Ok",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: verde,
                    fontSize: 15
                  ),
                ),
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
            ],
          );
        },
      );  
    } catch (e) {
      print("Erro no ShowMessageDialog: $e");
      return null;
    }
  }

  //========================================================
  /// Metodo para criar uma caixa de dialogo
  //========================================================
  static Future showQuestionDialog(String title, String message, int type, BuildContext context) {
    try {
      return showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            backgroundColor: branco,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(20))
            ),
            title: Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _typeColor[type],
                fontSize: 20,
                fontWeight: FontWeight.bold
              ),
            ),
            content: Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: cinzaEscuro,
                fontSize: 15
              ),
            ),
            actions: <Widget>[
              FlatButton(
                child: Text(
                  "Sim",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: verde,
                    fontSize: 15
                  ),
                ),
                onPressed: () {
                  Navigator.pop(context, "Sim");
                },
              ),
              FlatButton(
                child: Text(
                  "Não",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: vermelho,
                    fontSize: 15
                  ),
                ),
                onPressed: () {
                  Navigator.pop(context, "Não");
                },
              ),
            ],
          );
        },
      );  
    } catch (e) {
      print("Erro no ShowMessageDialog: $e");
      return null;
    }
  }

  //=============================================================
  /// Exibe um dialog para abrir a camera ou a galeria
  //=============================================================
  static Future<void> showDialogImage(BuildContext fatherContext, Function getFromCamera, Function getFromGallery) async {
    return showDialog(
      context: fatherContext,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: branco,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(20))
          ),
          content: Container(
            height: 150,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: <Widget>[
                Text("Alterar imagem usando:",
                  textAlign: TextAlign.left,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                    color: branco
                  ),  
                ),
                SizedBox(height: 20),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: <Widget>[
                    Container(
                      height: 60,
                      width: 60,
                      decoration: BoxDecoration(
                        color: Colors.green,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: IconButton(
                        icon: Icon(
                          Icons.camera_alt,
                          color: branco,
                        ),
                        onPressed: () async {
                          Navigator.pop(context);
                          await getFromCamera();
                        },
                      ),
                    ),
                    Container(
                      height: 60,
                      width: 60,
                      decoration: BoxDecoration(
                        color: Colors.green,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: IconButton(
                        icon: Icon(
                          Icons.photo,
                          color: branco,
                        ),
                        onPressed: () async {
                          Navigator.pop(context);
                          await getFromGallery();
                        },
                      ),
                    )
                  ],
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: <Widget>[
                    Text("Camera",
                      textAlign: TextAlign.left,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w500,
                        color: branco
                      ),  
                    ),
                    Text("Galeria",
                      textAlign: TextAlign.left,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w500,
                        color: branco
                      ),  
                    ),
                  ],
                )
              ],
            ),
          ),
        );
      }
    );
  }
}
