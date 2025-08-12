// Copyright 2014 The Flutter Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

//import 'dart:nativewrappers/_internal/vm/lib/ffi_patch.dart';

import 'package:flutter/widgets.dart';
import 'package:snowplow_tracker/snowplow_tracker.dart';
import 'package:path/path.dart' as path;
import 'dart:ffi' as ffi;
import 'package:ffi/ffi.dart';
import 'dart:io' show Platform, Directory;



typedef add_native = ffi.Int32 Function(ffi.Int32 a, ffi.Int32 b);
typedef AddNative = int Function(int a, int b);

typedef create_tracker = ffi.Int32 Function(ffi.Pointer<Utf8> uri);
typedef CreateTracker = int Function(ffi.Pointer<Utf8> uri);

typedef create = ffi.Void Function(ffi.Pointer<Utf8> uri);
typedef Create = void Function(ffi.Pointer<Utf8> uri);

typedef SetDllDirectoryNative = ffi.Int32 Function(ffi.Pointer<Utf16> lpPathName);
typedef SetDllDirectoryDart = int Function(ffi.Pointer<Utf16> lpPathName);

class NativeBridge {
  late ffi.DynamicLibrary _lib;
  

  NativeBridge() {
    // Путь к DLL зависит от места расположения файла
    _lib = _loadLibrary();
  }
  var libraryPath = path.join(
    Directory.current.path,
    'lib',
    'ffi',
    //'snowplow.dll',
    //'sp.dll'
    'snowplow-example.dll',
  );

  void setDllDirectory(String path) {
    final ffi.DynamicLibrary kernel32 = ffi.DynamicLibrary.open('kernel32.dll');
    final setDllDir = kernel32.lookupFunction<SetDllDirectoryNative, SetDllDirectoryDart>('SetDllDirectoryW');
    final pathPtr = path.toNativeUtf16();
    setDllDir(pathPtr);
    malloc.free(pathPtr);
  }


  ffi.DynamicLibrary _loadLibrary() {
    
    if (Platform.isWindows) {
      return ffi.DynamicLibrary.open(libraryPath);
      //return ffi.DynamicLibrary.open(r'C:\work\sp-cpp3\build-app\Debug\snowplow-example.dll');
    } else {
      throw UnsupportedError('This platform is not supported.');
    }
  }

  int add(int a, int b) {
    final addPointer = _lib.lookupFunction<add_native, AddNative>('_ZN8snowplow8Snowplow4add1Eii');
    return addPointer(a, b);
  }

  int createTracker(String uri) {
    setDllDirectory('C:\\work\\flutter\\flutter\\examples\\hello_world\\lib\\ffi');
    final str = 'Hello, native!'.toNativeUtf8();
    final ins = _lib.lookupFunction<create_tracker, CreateTracker>('create');
    //final createTr = _lib.lookupFunction<create_tracker, CreateTracker>('createTracker');
    return 1;//createTr(str);
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  /// create a Snowplow tracker instance
  // final SnowplowTracker tracker = await Snowplow.createTracker(
  //     namespace: 'ns1',
  //     endpoint: const String.fromEnvironment('ENDPOINT',
  //         defaultValue: 'http://localhost:9090'),
  //     trackerConfig: const TrackerConfiguration(
  //         appId: 'demo_app',
  //         webPageContext: false,
  //         devicePlatform: DevicePlatform.pc,
  //         webActivityTracking:
  //             WebActivityTracking(minimumVisitLength: 15, heartbeatDelay: 10),
  //         platformContextProperties: PlatformContextProperties(
  //           appleIdfa: '12345678-1234-1234-1234-123456789012',
  //           androidIdfa: '12345678-1234-1234-1234-123456789012',
  //         ),
  //         jsMediaPluginURL: 'media.js'),
  //     gdprConfig: const GdprConfiguration(
  //         basisForProcessing: 'consent',
  //         documentId: 'consentDoc-abc123',
  //         documentVersion: '0.1.0',
  //         documentDescription:
  //             'this document describes consent basis for processing'),
  //     subjectConfig: const SubjectConfiguration(userId: 'XYZ'));
  // final MediaTracking mediaTracking = await tracker.startMediaTracking(
  //     const MediaTrackingConfiguration(id: "demo-media-tracking-id"));

  


  final native = NativeBridge();

  final result = native.createTracker("Hello");
  //final result = native.add(1,2);
  print('Result: $result');


  runApp(
    const Center(child: Text('Hello, world!', key: Key('title'), textDirection: TextDirection.ltr)),
  );
}
