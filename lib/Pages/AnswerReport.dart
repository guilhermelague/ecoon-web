import 'dart:convert';
import 'dart:io';
import 'package:ecoon_web/Services/Config.dart';
import 'package:ecoon_web/Widgets/MessageDialog.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:http/http.dart' as http;
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:unicorndial/unicorndial.dart';

class AnswerReport extends StatefulWidget {
  final String iddenuncia;
  final String cpf;

  const AnswerReport({Key key, this.iddenuncia, this.cpf}) : super(key: key);

  @override
  _AnswerReportState createState() => _AnswerReportState();
}

class _AnswerReportState extends State<AnswerReport> {
  List<File> imageFile = [];
  int currentindex;

  //========================================================
  // Este método recebe uma imagem do tipo File, comprime e devolve como uma lista de bytes (lista de int)
  //========================================================
  Future<List<int>> compressFileToList(File file) async {
    var result = await FlutterImageCompress.compressWithFile(
      file.absolute.path,
      minWidth: 1200,
      minHeight: 900,
      quality: 85,
      rotate: 0,
    );
    return result;
  }
  
  //====================================================
  //
  //====================================================
  Future<void> atenderDenuncia(String cpf, String iddenuncia) async {
    for(var i = 0; i < imageFile.length; i++){

      String base64Image = base64Encode(await compressFileToList(imageFile[i]));
      String fileName = imageFile[i].path.split("/").last;

      http.post(
        Uri.parse("${baseUrl}admin/cadastrar-fotos"),
        body: {"cpf": "$cpf", "denuncia_id_denuncia": "$iddenuncia", "image": base64Image, "name": fileName,}
      ).then((res){
        var resposta = json.decode(res.body); 

        print("STATUSCODE FOTOS: ${res.statusCode}");

        if(resposta["erro"] != null){
          print("ERRO: ${resposta["erro"]}");
        }
      }).catchError((onError){
        print("ERRO NO METODO DE FOTOS: $onError");
      });
    }

    http.post(
      Uri.parse("${baseUrl}admin/atualizar-denuncia"),
      body: {"id_denuncia": "$iddenuncia", "status": "Atendida"}
    ).then((res){
      var resposta = json.decode(res.body); 

      print("STATUSCODE ATUALIZAÇÃO: ${res.statusCode}");

      if(resposta["erro"] != null){
        print("ERRO: ${resposta["erro"]}");
      }
      
      Navigator.pop(context, "A denúncia foi atendida com sucesso!");
    }).catchError((onError){
      print("ERRO AO ATUALIZAR DENUNCIA: $onError");
    });
  }

  //=====================================================
  // 
  //=====================================================
  Future<Null> abrirGaleria() async{
    if(imageFile.length < 5){
      ImagePicker imagePicker = new ImagePicker();
      PickedFile pickedFile = await imagePicker.getImage(source: ImageSource.gallery);
      File file = File(pickedFile.path);

      setState(() {
        if(file != null){
          imageFile.add(file);
        }
      });
    }else{
      MessageDialog.showMessageDialog("Atenção", "Você pode adicionar no maximo 5 fotos", MessageDialog.WARNING, context);
    }
  }

  //=====================================================
  // 
  //=====================================================
  Future<Null> abrirCamera() async{
    if(imageFile.length < 5){
      ImagePicker imagePicker = new ImagePicker();
      PickedFile pickedFile = await imagePicker.getImage(source: ImageSource.camera);
      File file = File(pickedFile.path);

      setState(() {
        if(file != null){
          imageFile.add(file);
        }
      });
    }else{
      MessageDialog.showMessageDialog("Atenção", "Você pode adicionar no maximo 5 fotos", MessageDialog.WARNING, context);
    }
  }

  //=====================================================
  // 
  //=====================================================
  void removeImage(int index){
    setState(() {
      imageFile.removeAt(index);
    });
  }

  //=====================================================
  // 
  //=====================================================
  Widget noImage(double height, double width){
    return Container(
      height: height - height*0.2,
      width: width,
      alignment: Alignment.center,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Icon(Icons.photo_library, color: Colors.white, size: 100),
          Text("Nenhuma foto adicionada.", style: TextStyle(color: Colors.white)),
          Text("Adicione até 5 fotos para o atendimento da denúncia.", style: TextStyle(color: Colors.white))
        ],
      )
    );
  }

  //=====================================================
  // 
  //=====================================================
  Widget imagesSwipeList(double height, double width){ 
    return Container(
      height: height - height*0.3,
      padding: EdgeInsets.only(top: 20),
      child: Stack(
        children: <Widget>[
          CarouselSlider(
            options: CarouselOptions(
              autoPlay: false,
            enableInfiniteScroll: false,
            viewportFraction: 0.85,
            height: 450.0,
            onPageChanged: (index, reason) {
              setState(() {
                currentindex = index;
              });
            },
            ),
            items: imageFile.map((image) {
              return Builder(
                builder: (BuildContext context) {
                  return Padding(
                    padding: EdgeInsets.only(left: 10, right: 10),
                    child: Column(
                      children: <Widget>[
                        Container(
                          height: 50,
                          width: double.maxFinite,
                          child: Center(
                            child: Text("Imagem ${imageFile.indexOf(image)+1}", style: TextStyle(color: Colors.white))
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black,
                            borderRadius: BorderRadius.only(topLeft: Radius.circular(10), topRight: Radius.circular(10))
                          ),
                        ),
                        Container(
                          height: 320,
                          width: double.maxFinite,
                          color: Colors.black,
                          child: Image.file(image),
                        ),
                        Container(
                          height: 50,
                          width: double.maxFinite,
                          decoration: BoxDecoration(
                            color: Colors.black,
                            borderRadius: BorderRadius.only(bottomLeft: Radius.circular(10), bottomRight: Radius.circular(10))
                          ),
                          child: IconButton(
                            onPressed: (){
                              removeImage(imageFile.indexOf(image));
                            },
                            color: Colors.white,
                            icon: Icon(Icons.delete),
                          ),
                        )
                      ],
                    ),
                  );
                },
              );
            }).toList(),
          ),
          Positioned(
            left: width/2 - 20,
            bottom: 5,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: _dots()
            )
          )
        ],
      )
    );
  }

  //=====================================================
  // 
  //=====================================================
  List<Widget> _dots() {
    List<Widget> lista = [];
    
    imageFile.forEach((f){
      lista.add(
        Container(
          width: 8.0,
          height: 8.0,
          margin: EdgeInsets.symmetric(vertical: 10.0, horizontal: 2.0),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: currentindex == imageFile.indexOf(f) ? Color.fromRGBO(0, 0, 10, 0.9) : Color.fromRGBO(0, 0, 10, 0.4)
          ),
        ));
    });
    return lista;
  }

  @override
  void initState() {
    print("CPF: ${widget.cpf}");
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    var now = new DateTime.now();
    String formattedDate = DateFormat('d/M/y').format(now);
    MediaQueryData queryData = MediaQuery.of(context);
    var childButtons = List<UnicornButton>();
  
    childButtons.add(UnicornButton(
      hasLabel: true,
      labelText: "Camera",
      labelColor: Colors.black,
      labelHasShadow: false,
      currentButton: FloatingActionButton(
        heroTag: "camera",
        backgroundColor: Color(0xff075E54),
        mini: true,
        child: Icon(Icons.camera_alt, color: Colors.white),
        onPressed: () async => await abrirCamera(),
      )
    ));

    childButtons.add(UnicornButton(
      hasLabel: true,
      labelText: "Galeria",
      labelColor: Colors.black,
      labelHasShadow: false,
      currentButton: FloatingActionButton(
        heroTag: "galeria",
        backgroundColor: Color(0xff075E54),
        mini: true,
        child: Icon(Icons.photo_library, color: Colors.white),
        onPressed: () async => await abrirGaleria(),
        isExtended: true,
      )
    ));

    return Scaffold(
      backgroundColor: new Color(0xff075E54),
      appBar: AppBar(
        title: Text("Atendimento"),
        centerTitle: true,
      ),
      body: Container(
        color: Color(0xff075E54),
        child: ListView(
          padding: EdgeInsets.all(10),
          children: <Widget>[
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: <Widget>[
                Text("Data:", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                Padding(
                  padding: EdgeInsets.only(left: 10),
                  child: Text(formattedDate.toString(), style: TextStyle(color: Colors.white, fontSize: 15)),
                ),
                imageFile.length == 0 ?  
                noImage(queryData.size.height, queryData.size.width) 
                :
                imagesSwipeList(queryData.size.height, queryData.size.width),

              ],
            ),
          ],
        ),
      ),
      
      
      
      floatingActionButton: UnicornDialer(
        backgroundColor: Color.fromRGBO(255, 255, 255, 0.0),
        parentButtonBackground: Color(0xff075E54),
        orientation: UnicornOrientation.VERTICAL,
        parentButton: Icon(Icons.add, color: Colors.white),
        childButtons: childButtons
      ),
      
      bottomNavigationBar: imageFile.length == 0 ?  
      Container(
        height: 0,
      )
      :
      Container(
        height: 70,
        width: double.infinity,
        color: Color(0xff075E54),
        child: Column(
          children: <Widget>[
            Row(
              children: <Widget>[
                imageFile.length <= 0 ? 
                  Container()
                :
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(top: 5, left: 2.5, right: 5),
                    child: ButtonTheme(
                      height: 50.0,
                      minWidth: 160,
                      child: RaisedButton(
                        onPressed: () async {
                          await atenderDenuncia(widget.cpf, widget.iddenuncia);
                          
                        },
                        color: Colors.green,
                        child: Text("Concluir atendimento", style: TextStyle(color: Colors.white)),
                        shape: new RoundedRectangleBorder(borderRadius: new BorderRadius.circular(30)),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        )
      )
    );
  }
}
