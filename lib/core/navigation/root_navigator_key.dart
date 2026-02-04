import 'package:flutter/material.dart';

/// Navigator key raíz para poder mostrar overlays (loader global) sin depender
/// de context de pantallas que pueden desmontarse durante navegación.
final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();
