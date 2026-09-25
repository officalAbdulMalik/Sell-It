import 'package:flutter/material.dart';

/// Global route observer used to track navigation events and notify
/// [RouteAware] widgets (such as video players) when routes are pushed or popped.
final RouteObserver<ModalRoute<dynamic>> routeObserver =
    RouteObserver<ModalRoute<dynamic>>();
