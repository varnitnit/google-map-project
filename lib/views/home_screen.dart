import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:varnitmap/constant/app_config.dart';
import 'package:varnitmap/constant/app_dimensions.dart';
import 'package:varnitmap/services/internet_service.dart';
import 'package:varnitmap/utils/common_alerts.dart';
import 'package:varnitmap/utils/common_methods.dart';
import 'package:varnitmap/utils/common_textfield.dart';
import 'package:varnitmap/utils/location_helper.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  RoutesApiMapScreenState createState() => RoutesApiMapScreenState();
}

class RoutesApiMapScreenState extends State<HomeScreen> with WidgetsBindingObserver, TickerProviderStateMixin {
  //late GoogleMapController mapController;
  Completer<GoogleMapController>? googleMapsController = Completer<GoogleMapController>();
  double? _originLatitude;
  double? _originLongitude;
  double? _destLatitude;
  double? _destLongitude;
  Map<MarkerId, Marker> markers = {};
  Map<PolylineId, Polyline> polylines = {};
  List<LatLng> polylineCoordinates = [];
  late PolylinePoints polylinePoints;
  bool isLoading = false;
  String? errorMessage;
  RoutesApiResponse? currentResponse;
  CameraPosition? initialCameraPosition;
  TextEditingController pickCon = TextEditingController();
  TextEditingController dropCon = TextEditingController();
  @override
  void initState() {
    super.initState();
    polylinePoints = PolylinePoints.enhanced(AppConfig.googleMapApikey);
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      WidgetsBinding.instance.addObserver(this);
      bool networkStatus = await isInternetConnected();
      if (!networkStatus) {
        commonSnackbarInternet();
      }
      var sta = await checkLocationPermission();
      //  _addMarker(LatLng(latitude ?? 23.0, longitude ?? 72.0), "my_location", BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue));

      initialCameraPosition = CameraPosition(target: LatLng(latitude ?? 23.0, longitude ?? 72.0), zoom: 8.5);
      // setState(() {});
      if (sta == true) {
        await moveMapCamera(LatLng(latitude, longitude));
      }
    });
  }

  @override
  Future<void> didChangeAppLifecycleState(AppLifecycleState state) async {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
      printDataCustom("inside resume");
      await closeLocationDialog();
      await Future.delayed(Duration(seconds: 1));
      await checkLocationPermission();
      bool networkStatus = await isInternetConnected();
      if (!networkStatus) {
        commonSnackbarInternet();
      }
    }
  }

  Future moveMapCamera(
    LatLng target, {
    double zoom = 8.5,
    double bearing = 0,
    bool isCalledAgain = false,
    Completer<GoogleMapController>? googleMapsControllern,
  }) async {
    try {
      if (googleMapsControllern != null) {
        googleMapsController = googleMapsControllern;
      }
      printDataCustom('inside move map acmra$target===${googleMapsControllern?.isCompleted}==${googleMapsController?.isCompleted}');

      googleMapsController ??= Completer<GoogleMapController>();

      CameraPosition newCameraPosition = CameraPosition(target: target, zoom: zoom, bearing: bearing);

      GoogleMapController? controller = await googleMapsController?.future;
      controller?.animateCamera(CameraUpdate.newCameraPosition(newCameraPosition));
      _addMarker(LatLng(latitude ?? 23.0, longitude ?? 72.0), "my_location", BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure));
      setState(() {});
    } catch (e) {
      printDataCustom("move cam error==${e.toString()}");
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (googleMapsController != null && googleMapsController!.isCompleted) {
      googleMapsController!.future
          .then((controller) {
            controller.dispose();
          })
          .catchError((error) {
            printDataCustom("Error disposing map controller: $error");
          });
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          SizedBox(height: kToolbarHeight / 2),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                spacing: 5,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        placesAutoCompleteTextFieldPick(controller: pickCon, context: context),
                        SizedBox(height: 10),
                        placesAutoCompleteTextFieldDrop(controller: dropCon, context: context),
                        SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            ElevatedButton(
                              onPressed: () {
                                clearData();
                              },
                              child: const Text('Clear Map'),
                            ),
                            ElevatedButton(onPressed: _getEnhancedRoute, child: const Text('Make Route')),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (currentResponse != null && currentResponse!.routes.isNotEmpty) ..._buildRouteInfo(),
                ],
              ),
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                GoogleMap(
                  initialCameraPosition: initialCameraPosition != null
                      ? initialCameraPosition!
                      : CameraPosition(target: LatLng(latitude, longitude), zoom: 12),
                  myLocationEnabled: true,
                  tiltGesturesEnabled: true,
                  compassEnabled: true,
                  scrollGesturesEnabled: true,
                  zoomGesturesEnabled: true,
                  myLocationButtonEnabled: true,
                  onTap: (LatLng position) {
                    _addMarker(position, "marker_${markers.length}", BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueMagenta));
                    setState(() {});
                  },
                  onMapCreated: (controller) {
                    if (googleMapsController != null && !(googleMapsController!.isCompleted)) {
                      googleMapsController!.complete(controller);
                    }
                  },
                  markers: Set<Marker>.of(markers.values),
                  polylines: Set<Polyline>.of(polylines.values),
                ),
                if (isLoading)
                  Container(
                    color: Colors.black26,
                    child: const Center(child: CircularProgressIndicator()),
                  ),
                if (errorMessage != null)
                  Positioned(
                    bottom: 16,
                    left: 16,
                    right: 16,
                    child: Card(
                      color: Colors.red[100],
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text('Error: $errorMessage', style: TextStyle(color: Colors.red[800])),
                      ),
                    ),
                  ),
                Positioned(
                  top: 16,
                  left: 16,
                  //  right: 16,
                  child: FloatingActionButton.extended(
                    onPressed: () async {
                      await moveMapCamera(LatLng(latitude, longitude));
                      _addMarker(
                        LatLng(latitude ?? 23.0, longitude ?? 72.0),
                        "my_location",
                        BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
                      );
                      setState(() {});
                      printDataCustom('markers==${markers.length}');
                    },
                    backgroundColor: Colors.white,
                    icon: const Icon(Icons.my_location, color: Colors.red),
                    label: Text('My Location', style: TextStyle(color: Colors.red[800])),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildRouteInfo() {
    final route = currentResponse!.routes.first;
    return [
      const SizedBox(height: 8),
      Column(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          const Text('Duration', style: TextStyle(fontWeight: FontWeight.bold)),
          Text(route.durationMinutes != null ? '${(route.durationMinutes?.toStringAsFixed(1))} min' : 'N/A'),
          SizedBox(height: 15),
          const Text('Distance', style: TextStyle(fontWeight: FontWeight.bold)),
          Text(route.distanceMeters != null ? '${(route.distanceMeters! / 1000).toStringAsFixed(1)} km' : 'N/A'),
        ],
      ),
    ];
  }

  _addMarker(LatLng position, String id, BitmapDescriptor descriptor) {
    MarkerId markerId = MarkerId(id);
    Marker marker = Marker(markerId: markerId, icon: descriptor, position: position);
    markers[markerId] = marker;
  }

  _addPolyLine(List<LatLng> coordinates, {Color color = Colors.green, String id = "poly"}) {
    PolylineId polylineId = PolylineId(id);
    Polyline polyline = Polyline(polylineId: polylineId, color: color, points: coordinates, width: 5);
    polylines[polylineId] = polyline;
    setState(() {});
    positionCameraToRoute(polylines.values.toSet());
    setState(() {});
  }

  positionCameraToRoute(Set<Polyline> polylines) async {
    try {
      if (polylines.length > 0) {
        if (polylines.first.points.isNotEmpty) {
          double minLat = polylines.first.points.first.latitude;
          double minLong = polylines.first.points.first.longitude;
          double maxLat = polylines.first.points.first.latitude;
          double maxLong = polylines.first.points.first.longitude;
          for (var poly in polylines) {
            for (var point in poly.points) {
              if (point.latitude < minLat) minLat = point.latitude;
              if (point.latitude > maxLat) maxLat = point.latitude;
              if (point.longitude < minLong) minLong = point.longitude;
              if (point.longitude > maxLong) maxLong = point.longitude;
            }
          }
          var c = await googleMapsController?.future;
          c?.animateCamera(CameraUpdate.newLatLngBounds(LatLngBounds(southwest: LatLng(minLat, minLong), northeast: LatLng(maxLat, maxLong)), 35));
        }
      }
      printDataCustom('vgvggvv==');
    } catch (e) {
      printDataCustom('error in  yo yo=$e');
    }
  }

  clearData() {
    setState(() {
      isLoading = false;
      errorMessage = null;
      polylineCoordinates.clear();
      polylines.clear();
      currentResponse = null;
      markers.clear();
      pickCon.clear();
      dropCon.clear();
    });
  }

  _getEnhancedRoute() async {
    if (pickCon.text.trim().isEmpty) {
      return commonSnackbarError(message: 'Please choose Starting point');
    }
    if (dropCon.text.trim().isEmpty) {
      return commonSnackbarError(message: 'Please choose destination point');
    }
    //clearData();
    isLoading = true;
    setState(() {});
    _addMarker(LatLng(_originLatitude!, _originLongitude!), "origin", BitmapDescriptor.defaultMarker);
    _addMarker(LatLng(_destLatitude!, _destLongitude!), "destination", BitmapDescriptor.defaultMarkerWithHue(90));
    try {
      RoutesApiResponse response = await polylinePoints.getRouteBetweenCoordinatesV2(
        request: RequestConverter.createEnhancedRequest(
          origin: PointLatLng(_originLatitude!, _originLongitude!),
          destination: PointLatLng(_destLatitude!, _destLongitude!),
        ),
      );

      setState(() {
        currentResponse = response;
      });

      if (response.routes.isNotEmpty) {
        final route = response.routes.first;
        if (route.polylinePoints != null) {
          final points = polylinePoints.convertToLegacyResult(response).points;
          final coordinates = points.map((point) => LatLng(point.latitude, point.longitude)).toList();
          _addPolyLine(coordinates, color: Colors.green);
        }
      } else {
        setState(() {
          errorMessage = response.errorMessage ?? 'No route found';
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = e.toString();
      });
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  placesAutoCompleteTextFieldPick({required TextEditingController controller, required BuildContext context}) {
    return GooglePlaceAutoCompleteTextField(
      textEditingController: controller,
      googleAPIKey: AppConfig.googleMapApikey,
      textInputAction: TextInputAction.done,
      textStyle: textfieldStyle(),
      boxDecoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.all(Radius.circular(cardRadius)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1), // Light shadow
            spreadRadius: 1,
            blurRadius: 8,
            offset: Offset(0, 0), // Vertical offset for shadow
          ),
        ],
      ),

      inputDecoration: InputDecoration(
        fillColor: Colors.white,
        filled: true,
        hintStyle: hintStyle(),
        hintText: "Starting point (source)",
        labelText: "Starting point (source)",
        border: borderField(borderColor: Colors.white),
        enabledBorder: borderField(borderColor: Colors.white),
        focusedBorder: borderField(borderColor: Colors.white),
        errorBorder: borderField(borderColor: Colors.white),
        suffixIcon: IconButton(
          icon: const Icon(Icons.clear),
          onPressed: () async {
            controller.clear();
            setState(() {});
          },
        ),
      ),
      debounceTime: 400,
      isLatLngRequired: true,
      getPlaceDetailWithLatLng: (Prediction prediction) async {
        dismissKeyboard();
        double? lat = double.tryParse(prediction.lat ?? '');
        double? lng = double.tryParse(prediction.lng ?? '');

        if (lat != null) {
          _originLatitude = lat;
          _originLongitude = lng;
          await moveMapCamera(LatLng(lat, lng!));
          hideKeyboard();
        }
        setState(() {});
      },

      itemClick: (Prediction prediction) {
        controller.text = prediction.description ?? "";
        controller.selection = TextSelection.fromPosition(TextPosition(offset: prediction.description?.length ?? 0));
        print("placeDetails ccc ${prediction.lat}");
        dismissKeyboard();
      },
      seperatedBuilder: Divider(),
      containerHorizontalPadding: 0,
      itemBuilder: (context, index, Prediction prediction) {
        return Container(
          padding: EdgeInsets.all(10),
          child: Row(
            children: [
              Icon(Icons.location_on),
              SizedBox(width: 7),
              Expanded(child: Text(prediction.description ?? "", style: textfieldStyle())),
            ],
          ),
        );
      },

      isCrossBtnShown: false,

      // default 600 ms ,
    );
  }

  placesAutoCompleteTextFieldDrop({required TextEditingController controller, required BuildContext context}) {
    return GooglePlaceAutoCompleteTextField(
      textEditingController: controller,
      googleAPIKey: AppConfig.googleMapApikey,
      textInputAction: TextInputAction.done,
      textStyle: textfieldStyle(),
      boxDecoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.all(Radius.circular(cardRadius)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1), // Light shadow
            spreadRadius: 1,
            blurRadius: 8,
            offset: Offset(0, 0), // Vertical offset for shadow
          ),
        ],
      ),

      inputDecoration: InputDecoration(
        fillColor: Colors.white,
        filled: true,
        hintStyle: hintStyle(),
        hintText: "Destination point",
        labelText: "Destination point",
        border: borderField(borderColor: Colors.white),
        enabledBorder: borderField(borderColor: Colors.white),
        focusedBorder: borderField(borderColor: Colors.white),
        errorBorder: borderField(borderColor: Colors.white),
        suffixIcon: IconButton(
          icon: const Icon(Icons.clear),
          onPressed: () async {
            controller.clear();
            setState(() {});
          },
        ),
      ),
      debounceTime: 400,
      isLatLngRequired: true,
      getPlaceDetailWithLatLng: (Prediction prediction) async {
        dismissKeyboard();
        double? lat = double.tryParse(prediction.lat ?? '');
        double? lng = double.tryParse(prediction.lng ?? '');

        if (lat != null) {
          _destLatitude = lat;
          _destLongitude = lng;
          await moveMapCamera(LatLng(lat, lng!));
          hideKeyboard();
        }
        setState(() {});
      },

      itemClick: (Prediction prediction) {
        controller.text = prediction.description ?? "";
        controller.selection = TextSelection.fromPosition(TextPosition(offset: prediction.description?.length ?? 0));
        print("placeDetails ccc ${prediction.lat}");
        dismissKeyboard();
      },
      seperatedBuilder: Divider(),
      containerHorizontalPadding: 0,
      itemBuilder: (context, index, Prediction prediction) {
        return Container(
          padding: EdgeInsets.all(10),
          child: Row(
            children: [
              Icon(Icons.location_on),
              SizedBox(width: 7),
              Expanded(child: Text(prediction.description ?? "", style: textfieldStyle())),
            ],
          ),
        );
      },

      isCrossBtnShown: false,

      // default 600 ms ,
    );
  }
}
