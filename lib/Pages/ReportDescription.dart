import 'dart:convert';
import 'package:ecoon_web/Pages/AnswerReport.dart';
import 'package:ecoon_web/Services/Config.dart';
import 'package:ecoon_web/Widgets/MessageDialog.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:carousel_slider/carousel_slider.dart';


class ReportDescription extends StatefulWidget {
  final String iddenuncia;
  final String idusuario;

  ReportDescription({Key key, this.iddenuncia, this.idusuario}) : super(key: key);

  @override
  _ReportDescriptionState createState() => _ReportDescriptionState();
}

class _ReportDescriptionState extends State<ReportDescription> {
  GoogleMapController mapController;
  bool isLoading = true, load = false, hasImage = false, hasImage2 = false, error = false;
  double latitude, longitude;
  String local, data, status, cpf;
  List<String> images = [];
  List<String> imagesatendimento = [];
  List<String> residuos = [];
  final Set<Marker> _markers = {};
  int currentindex;

  //========================================================
  //
  //========================================================
  void _onMapCreated(GoogleMapController controller) {
    setState(() {
      this.mapController = controller;
    });    
  }
  
  //========================================================
  //
  //========================================================
  void addMarker(double lat, double long) {
    setState(() {
      _markers.add(Marker(
        markerId: MarkerId(lat.toString()+long.toString()),
        position: LatLng(lat,long),
        icon: BitmapDescriptor.defaultMarker,
      ));
    });
  }
  
  //====================================================
  // Busca a denuncia do usuario pelo id do usuario e pelo id da denuncia
  //====================================================
  Future<void> buscaDenuncia(String idusuario, String iddenuncia, BuildContext context) async {
    print("id usuario: $idusuario, id denuncia: $iddenuncia");
    // busca dados principais da denuncia ------------------------------------------------------------
    http.post(
      Uri.parse("${baseUrl}admin/ver-denuncia"),
      body: {"id_usuario": "$idusuario", "id_denuncia": "$iddenuncia"}
    ).then((res){
      var resposta = json.decode(res.body);
      print("RESPOSTA: $resposta");
      if(resposta["erro"] != null){
        MessageDialog.showMessageDialog("Erro", resposta["erro"], MessageDialog.ERROR, context);
      }else{
        setState((){
          cpf = resposta["cpf"];
          data = resposta["data"];
          latitude = double.parse(resposta["latitude"]);
          longitude = double.parse(resposta["longitude"]);
          status = resposta["status"];
          addMarker(latitude, longitude);
        });        
      }
    }).catchError((onError){
      print("ERRO: $onError");
      MessageDialog.showMessageDialog("Erro", "Falha ao buscar os dados da denuncia", MessageDialog.ERROR, context);
      setState(() {
        error = true;
      });
    });

    //busca os residuos ------------------------------------------------------------
    http.post(
      Uri.parse("${baseUrl}admin/ver-residuos"), 
      body: {"id_usuario": "$idusuario", "id_denuncia": "$iddenuncia"}
    ).then((res){
      var resposta = json.decode(res.body);

      resposta.forEach((dado) {
        setState(() {
          residuos.add(dado["tipo"]);  
        });
      });
    }).catchError((onError){
      print("ERRO: $onError");
      MessageDialog.showMessageDialog("Erro", "Falha ao buscar os dados dos residuos", MessageDialog.ERROR, context);
    });
    
    //busca as fotos ------------------------------------------------------------
    http.post(
      Uri.parse("${baseUrl}admin/ver-fotos"), 
      body: {"id_usuario": "$idusuario", "id_denuncia": "$iddenuncia"}
    ).then((res) {
      
      var resposta = json.decode(res.body);

      resposta.forEach((dado) {
        setState(() {
          images.add(dado["imagem64"]); 
          if(dado["imagem64"] != null){
            hasImage = true;
          }   
        });
      });
      setState(() {
        isLoading = false;
      });
    }).catchError((err){
      print("ERRO: $err");
      MessageDialog.showMessageDialog("Erro", "Falha ao buscar os dados das fotos", MessageDialog.ERROR, context);
    });

    //busca as fotos do momento do atendimento da denuncia -----------------------------
    http.post(
      Uri.parse("${baseUrl}admin/ver-fotos-atendimento"), 
      body: {"id_usuario": "$idusuario", "id_denuncia": "$iddenuncia"}
    ).then((res) {
      
      var resposta = json.decode(res.body);

      resposta.forEach((dado) {
        setState(() {
          imagesatendimento.add(dado["imagem64"]);
          if(dado["imagem64"] != null){
            hasImage2 = true;
          }    
        });
      });
      setState(() {
        isLoading = false;
      });
    }).catchError((onError){
      print("ERRO: $onError");
      MessageDialog.showMessageDialog("Erro", "Falha ao buscar os dados das fotos", MessageDialog.ERROR, context);
    });
  }

  //====================================================
  //
  //====================================================
  Future<void> atualizarStatus(String idDenuncia, String status) async {
    http.post(
      Uri.parse("${baseUrl}admin/atualizar-denuncia"),
      body: {"id_denuncia": "$idDenuncia", "status": "Falsa"}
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
  void clearData(){
    images.clear();
    imagesatendimento.clear();
    residuos.clear();
  }

  //=====================================================
  // 
  //=====================================================
  Widget imagesSwipeList(List<String> imagens, double width){ 
    return Container(
      height: 450,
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
            items: imagens.map((image) {
              return Builder(
                builder: (BuildContext context) {
                  return Padding(
                    padding: EdgeInsets.only(left: 10, right: 10),
                    child: Column(
                      children: <Widget>[
                        ClipRRect(
                          borderRadius: BorderRadius.all(Radius.circular(10)),
                          child: Container(
                            height: 420,
                            width: double.maxFinite,
                            color: Colors.black,
                            child: Image.memory(base64Decode(image))
                          ),
                        )
                      ],
                    ),
                  );
                },
              );
            }).toList()
          ),
          Positioned(
            left: width/2 - 30,
            bottom: 10,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: _dots(imagens)
            )
          )
        ],
      )
    );
  }

  List<Widget> _dots(List<String> imagens) {
    List<Widget> lista = [];
    
    imagens.forEach((f){
      lista.add(
        Container(
          width: 8.0,
          height: 8.0,
          margin: EdgeInsets.symmetric(vertical: 10.0, horizontal: 2.0),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: currentindex == imagens.indexOf(f) ? Color.fromRGBO(0, 0, 10, 0.9) : Color.fromRGBO(0, 0, 10, 0.4)
          ),
        ));
    });

    return lista;
  }


  @override
  void initState() {
    
    buscaDenuncia(widget.idusuario, widget.iddenuncia, context);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    
    MediaQueryData queryData = MediaQuery.of(context);
    
    return 
      isLoading ? 
      Center(
        child: CircularProgressIndicator(),
      )
      :
      error ?
      Scaffold(
        backgroundColor: new Color(0xff075E54),
        appBar: AppBar(
          title: Text("Descrição da denúncia: " + widget.iddenuncia),
          centerTitle: true,
        ),
        body: Center(
          child: Text("Não foram encotrados os dados desta denúncia.", style: TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
        )
      )
      : 
      Scaffold(
      backgroundColor: new Color(0xff075E54),
      appBar: new AppBar(
        title: new Text("Descrição da denúncia: " + widget.iddenuncia),
        centerTitle: true,
      ),
      body: Scrollbar(
        child: ListView(
          children: <Widget>[
            Row(
              children: [
                Text("Data:", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                Text(data, style: TextStyle(color: Colors.white, fontSize: 15)),
                Spacer(flex: 1),
                Text("Status:", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                Text(status, style: TextStyle(color: Colors.white, fontSize: 15)),
                Spacer(flex: 1),
              ],
            ),
            Text("Tipos de resíduos:", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
            Wrap(
              spacing: 5,
              children: residuos.map((residuo){
                return Chip(
                  label: Text(residuo),
                  elevation: 5
                );
              }).toList(),
            ),
            Divider(color: Colors.transparent),
            Text("Fotos da denúncia: ", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
            hasImage == false ?
            Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text("Não foram encontradas imagens da sua denúncia.", style: TextStyle(color: Colors.white)),
                SizedBox(height: 20),
                Icon(Icons.mood_bad, color: Colors.white, size: 60)
              ],
            )
            :
            imagesSwipeList(images, queryData.size.width),
            Divider(color: Colors.transparent),
            
            status == "Atendida" ?
            
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: <Widget>[
                Text("Fotos do atendimento: ", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: Colors.white,
                      width: 1,
                    )
                  ),
                  width: 400,
                  height: 500,
                  child: hasImage2 == false ?
                Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Text("Não foram encontradas imagens da sua denúncia.", style: TextStyle(color: Colors.white)),
                    SizedBox(height: 20),
                    Icon(Icons.mood_bad, color: Colors.white, size: 60)
                  ],
                )
                :
                imagesSwipeList(imagesatendimento, queryData.size.width)
                )
              ],
            )
            : 
            SizedBox(height: 0),

            Divider(color: Colors.transparent),
            Text("Local:", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
            ClipRRect(
              borderRadius: BorderRadius.all(Radius.circular(10)),
              child: Container(
                width: 400,
                height: 200,
                child: GoogleMap(
                  tiltGesturesEnabled: false,
                  zoomGesturesEnabled: false,
                  rotateGesturesEnabled: false,
                  scrollGesturesEnabled: false,
                  onMapCreated: _onMapCreated,
                  initialCameraPosition: CameraPosition(
                    target: LatLng(latitude, longitude),
                    zoom: 15,
                  ),
                  mapType:  MapType.normal,
                  markers: _markers,
                ),
              )
            )
          ],
        ),
      ),
      bottomNavigationBar: status == "Atendida" ?
      Container(height: 0)
      :
      status == "Falsa" ?
      Container(height: 0)
      :
      Container(
        height: 70,
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: Colors.green.shade800,
              width: 1
            )
          )
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: <Widget>[
            ButtonTheme(
              height: 50.0,
              minWidth: queryData.size.width - (queryData.size.width * 0.54),
              child: RaisedButton(
                color: Colors.green,
                child: Text("Atender", style: TextStyle(color: Colors.white)),
                shape: new RoundedRectangleBorder(borderRadius: new BorderRadius.circular(30)),
                onPressed: () async {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => AnswerReport(cpf: cpf, iddenuncia: widget.iddenuncia)),
                  );
                  if(result == null){
                    
                  }else{
                    print("Informações: ");
                    print("${widget.idusuario}");
                    print("${widget.iddenuncia}");
                    clearData();
                    buscaDenuncia(widget.idusuario, widget.iddenuncia, context);
                    MessageDialog.showMessageDialog("Sucesso!", result, MessageDialog.SUCCESS, context);
                  }
                },
              ),
            ),
            ButtonTheme(
              height: 50.0,
              minWidth: queryData.size.width - (queryData.size.width * 0.54),
              child: RaisedButton(
                color: Colors.red,
                child: Text("Denúncia falsa", style: TextStyle(color: Colors.white)),
                shape: new RoundedRectangleBorder(borderRadius: new BorderRadius.circular(30)),
                onPressed: () {
                  atualizarStatus(widget.iddenuncia, "Falsa");
                },
              ),
            )
          ],
        )
      )
    );
  }
}