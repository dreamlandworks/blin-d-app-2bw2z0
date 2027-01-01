// Automatic FlutterFlow imports
import '/backend/backend.dart';
import '/backend/schema/structs/index.dart';
// Imports other custom widgets
// Imports custom actions
// Imports custom functions
import 'package:flutter/material.dart';
// Begin custom widget code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

// Imports other custom widgets
// Imports custom actions
// Imports custom functions

// ignore_for_file: library_private_types_in_public_api

// Imports other custom widgets
// Imports custom actions
// Imports custom functions

import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;

class SmartImage extends StatefulWidget {
  const SmartImage({
    super.key,
    this.width,
    this.height,
    this.filePath,
    this.isCircle = false,
  });

  final double? width;
  final double? height;
  final FilePathsStruct? filePath; // Using your Data Type
  final bool isCircle;

  @override
  SmartImageState createState() => SmartImageState();
}

class SmartImageState extends State<SmartImage> {
  Widget _placeholder(BuildContext context) {
    return ColoredBox(
      color: FlutterFlowTheme.of(context).alternate,
      child: Icon(
        Icons.person,
        color: FlutterFlowTheme.of(context).secondaryText,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // 1. Extract paths from the Struct
    final String? localPath = widget.filePath?.localPath;
    final String? networkUrl = widget.filePath?.gcsUrl;

    // 2. Decide which source to use.
    // Use the network URL on web, or when the local file is missing.
    bool useNetwork = kIsWeb || localPath == null || localPath.isEmpty;

    // Check if file actually exists on mobile disk
    if (!useNetwork) {
      if (!File(localPath.replaceFirst('file://', '')).existsSync()) {
        useNetwork = true;
      }
    }

    final String finalPath = useNetwork ? (networkUrl ?? '') : localPath!;

    // 3. Build the Image Widget
    Widget imageWidget;

    if (finalPath.isEmpty) {
      imageWidget = _placeholder(context);
    } else if (useNetwork) {
      imageWidget = Image.network(
        finalPath,
        width: widget.width,
        height: widget.height,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _placeholder(context),
      );
    } else {
      imageWidget = Image.file(
        File(finalPath.replaceFirst('file://', '')),
        width: widget.width,
        height: widget.height,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _placeholder(context),
      );
    }

    // 4. Apply Shape (Circle or Rectangle)
    if (widget.isCircle) {
      return Container(
        width: widget.width,
        height: widget.width, // Force square for circle
        decoration: const BoxDecoration(shape: BoxShape.circle),
        child: ClipOval(child: imageWidget),
      );
    } else {
      return ClipRRect(
        borderRadius:
            BorderRadius.circular(0), // Change this if you want rounded corners
        child: imageWidget,
      );
    }
  }
}
