import 'dart:convert';
import 'package:ecoon_web/Models/Usuario.dart';
import 'package:ecoon_web/Pages/AnalysisPage.dart';
import 'package:ecoon_web/Pages/InfoPage.dart';
import 'package:ecoon_web/Pages/ReportsPage.dart';
import 'package:ecoon_web/Pages/UsersPage.dart';
import 'package:ecoon_web/Services/Config.dart';
import 'package:ecoon_web/Widgets/MessageDialog.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;

class Principal extends StatefulWidget {
  
  @override
  _Principal createState() => _Principal();
}

class _Principal extends State<Principal> {
  GoogleMapController mapController;
  List<dynamic> denuncias = [];
  bool isLoading = true;
  double latitude, longitude;
  final Set<Marker> _markers = {};
  MapType _currentMapType = MapType.normal;
  String endereco = "";
  String nome = "Administrador";

  //========================================================
  // 
  //========================================================
  void _onMapTypeButtonPressed() {
    setState(() {
      _currentMapType = _currentMapType == MapType.normal ? MapType.satellite : MapType.normal;
    });
  }

  //========================================================
  // 
  //========================================================
  void _onMapCreated(GoogleMapController controller) {
    setState((){
      this.mapController = controller;
    });    
  }
  
  //========================================================
  // 
  //========================================================
  void addMarker(String data, String usuario, String status, double lat, double long) {
    setState(() {
      _markers.add(Marker(
        markerId: MarkerId(lat.toString()+long.toString()),
        position: LatLng(lat,long),
        infoWindow: InfoWindow(
          title: data,
          snippet: "Autor: " + usuario + ", Status: " + status
        ),
        icon: status == "Em aberto" ? BitmapDescriptor.defaultMarker : BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
      ));
    });
  }

  //========================================================
  // 
  //========================================================
  searchAndNavigate() async {
    try {
      List<Placemark> placemark = await Geolocator().placemarkFromAddress(endereco);

      mapController.animateCamera(CameraUpdate.newCameraPosition(
        CameraPosition(
          target: LatLng(placemark[0].position.latitude, placemark[0].position.longitude),
          zoom: 15 
        )
      ));  
    } catch (e) {
      MessageDialog.showMessageDialog("Atenção!", "Este local não existe!", MessageDialog.WARNING, context);
    }
  }

  //====================================================
  // Busca todas as denuncias do sistema
  //====================================================
  Future<void> buscaDenuncias() async {
    
    http.post(
      Uri.parse("${baseUrl}user/ver/todas-denuncias"),
      body: {"id_usuario": "nada"}
    ).then((res){
      denuncias = json.decode(res.body);
    
      denuncias.forEach((dado) {
        addMarker(dado["data"], dado["nome_usuario"], dado["status"], double.parse(dado["latitude"]), double.parse(dado["longitude"]));
      });

      setState(() {
        isLoading = false;
      });
    }).catchError((onError){
      print("ERRO: $onError");
      MessageDialog.showMessageDialog("Erro", "Falha ao buscar os dados", MessageDialog.WARNING, context);
    });
  }
  
  //========================================================
  // 
  //========================================================
  Future getMyLocation() async {
    //GeolocationStatus geolocationStatus = await Geolocator().checkGeolocationPermissionStatus();
    Position position = await Geolocator().getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
    
    setState(() {
      latitude = position.latitude;
      longitude = position.longitude;
    });
  }

  //========================================================
  // 
  //========================================================
  void sair(){
    Usuario.clearStorage();
    Navigator.of(context).pushNamedAndRemoveUntil('/', ModalRoute.withName('/Principal'));
  }
  
  @override
  void initState() {
    super.initState();
    getMyLocation();
    buscaDenuncias();
  }

  @override
  Widget build(BuildContext context) {
    MediaQueryData queryData = MediaQuery.of(context);
    
    return Scaffold(
      appBar: AppBar(
        title: Text("Ecoon"),
        centerTitle: true,
      ),  
      drawer: Drawer(
        child:  Container(
          color: new Color(0xff075E54),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: <Widget>[
              Container(
                child: Card(
                margin: EdgeInsets.only(top: 30, left: 5, right: 5),
                color: Color(0xff075E54),
                child: Padding(
                  padding: EdgeInsets.all(30),
                    child: Image.asset("assets/ecoonbranco.png")
                  ),
                )
              ),
              Container(
                color: new Color(0xff075E54),
                width: queryData.size.width,
                height: queryData.size.height - (queryData.size.height*0.3),
                child: Card(
                  color: new Color(0xff075E54),
                  child: Column(
                    children: <Widget>[
                      ListTile(
                        leading: Icon(Icons.person, color: Colors.white, size: 25),
                        title: Text(nome, style: TextStyle(color: Colors.white, fontSize: 20)),
                        onTap: () {},
                      ),
                      ListTile(
                        leading: Icon(Icons.list, color: Colors.white, size: 25),
                        title: Text("Denúncias", style: TextStyle(color: Colors.white, fontSize: 20)),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => ReportsPage()),
                          );
                        },
                      ),
                      ListTile(
                        leading: Icon(Icons.people, color: Colors.white, size: 25),
                        title: Text("Usuários", style: TextStyle(color: Colors.white, fontSize: 20)),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => UsersPage()),
                          );
                        },
                      ),
                      ListTile(
                        leading: Icon(Icons.insert_chart, color: Colors.white, size: 25),
                        title: Text("Análise de dados", style: TextStyle(color: Colors.white, fontSize: 20)),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => AnalysisPage()),
                          );
                        },
                      ),
                      ListTile(
                        leading: Icon(Icons.info, color: Colors.white, size: 25),
                        title: Text("Sobre", style: TextStyle(color: Colors.white, fontSize: 20)),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => InfoPage()),
                          );
                        },
                      ),
                      ListTile(
                        leading: Icon(Icons.exit_to_app, color: Colors.white, size: 25),
                        title: Text("Sair", style: TextStyle(color: Colors.white, fontSize: 20)),
                        onTap: () => sair()
                      )
                    ],
                  ),
                )
              )
            ],
          ),
        ),
        
      ),
      body: latitude == null
      ? Center(
          child: CircularProgressIndicator()
        )
      : new Stack(
        children: <Widget>[
          //  GoogleMap(
          //   onMapCreated: _onMapCreated,
          //   initialCameraPosition: CameraPosition(
          //     target: LatLng(latitude, longitude),
          //     zoom: 15,
          //   ),
          //   myLocationEnabled: true,
          //   mapType: _currentMapType,
          //   markers: _markers,
          // ),
          Positioned(
            top: 10,
            left: 15,
            right: 65,
            child: Container(
              height: 50,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: new BorderRadius.circular(10),
                color: Colors.white
              ),
              child: TextField(
                decoration: InputDecoration(
                  hintText: "Digite o endereço",
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.only(left: 15, top: 15),
                  suffixIcon: IconButton(
                    icon: Icon(Icons.search),
                    onPressed: searchAndNavigate,
                    iconSize: 30
                  )
                ),
                onChanged: (val) {
                  setState(() {
                    endereco = val;
                  });
                },
              ),
            ),
          ),
          Positioned(
            bottom: 100,
            right: 10,
            child: Column(
              children: <Widget> [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: new Color(0xff075E54),
                    borderRadius: BorderRadius.circular(30)
                  ),
                  child: IconButton(
                    tooltip: "Alterar tipo de Mapa",
                    onPressed: _onMapTypeButtonPressed,
                    color: Color(0xff075E54),
                    icon: Icon(Icons.map, color: Colors.white ,size: 26.0),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: 15,
            top: 70,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Container(
                height: 65,
                width: 150,
                color: Colors.white,
                child: Column(
                  children: <Widget>[
                    Padding(
                      padding: EdgeInsets.only(left: 5, top: 5, right: 5, bottom: 2.5),
                      child: Row(
                        children: <Widget>[
                          Icon(Icons.pin_drop, color: Colors.red),
                          Text("Denúncia em aberto"),
                        ],
                      )
                    ),
                    Padding(
                      padding: EdgeInsets.only(left: 5, top: 2.5, right: 5, bottom: 5),
                      child: Row(
                        children: <Widget>[
                          Icon(Icons.pin_drop, color: Colors.green),
                          Text("Denúncia atendida"),
                        ],
                      )
                    )
                  ],
                ),
              ),
            )
          )
        ],
      ),
    );
  }
}
