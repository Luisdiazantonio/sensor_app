import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:flutter/services.dart';
import 'dart:async';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Prueba con acelerómetro',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      ),
      home: const AcelerometroPage(title: 'Initial D'),
    );
  }
}

class AcelerometroPage extends StatefulWidget {
  const AcelerometroPage({super.key, required this.title});

  final String title;

  @override
  State<AcelerometroPage> createState() => _AcelerometroPageState();
}

class _AcelerometroPageState extends State<AcelerometroPage> {
  bool juegoTerminado = false;
  bool esperandoInicio = true;
  int contador = 3;
  int nivel = 1;
  bool animandoVictoria = false;
  double escalaCasco = 1.0;
  double opacidadCasco = 1.0;

  double tiltX = 0;
  double tiltY = 0;

  double posX = 20;
  double posY = 20;

  double holeX = 280;
  double holeY = 520;

  String estado = "";

  void cargarNivel() {
    if (nivel == 1) {
      // zona segura de inicio
      posX = 4;
      posY = 4;

      holeX = 300;
      holeY = 564;

      obstaculos = [
        Offset(64, 4),
        Offset(84, 10),
        Offset(100, 20),
        Offset(120, 20),
        Offset(140, 20),
        Offset(160, 20),
        Offset(175, 21),
        Offset(191, 20),
        Offset(207, 20),
        Offset(222, 21),
        Offset(236, 25),
        Offset(250, 35),
        Offset(264, 50),
        Offset(274, 67),
        Offset(274, 87),
        Offset(280, 107),
        Offset(274, 127),
        Offset(260, 147),
        Offset(243, 167),
        Offset(227, 180),
        Offset(207, 187),
        Offset(195, 207),
        Offset(185, 220),
        Offset(175, 232),
        Offset(160, 242),
        Offset(145, 252),
        Offset(130, 260),
        Offset(120, 270),
        Offset(104, 280),
        Offset(167, 254),
        Offset(180, 264),
        Offset(195, 276),
        Offset(210, 286),
        Offset(225, 290),
        Offset(240, 290),
        Offset(253, 296),
        Offset(270, 300),
        Offset(274, 316),
        Offset(273, 334),
        Offset(274, 348),
        Offset(274, 364),
        Offset(274, 384),
        Offset(274, 104),
        Offset(263, 420),
        Offset(250, 435),
        Offset(243, 451),
        Offset(235, 466),
        Offset(263, 486),
        Offset(274, 500),
        Offset(284, 504),
        Offset(300, 506),

        // otro lado de pista
        Offset(0, 60),
        Offset(20, 70),
        Offset(40, 80),
        Offset(60, 90),
        Offset(80, 100),
        Offset(100, 100),
        Offset(120, 100),
        Offset(140, 100),
        Offset(160, 100),
        Offset(130, 110),
        Offset(120, 127),
        Offset(110, 145),
        Offset(94, 157),
        Offset(84, 167),
        Offset(70, 180),
        Offset(60, 187),
        Offset(50, 197),
        Offset(40, 207),
        Offset(24, 220),
        Offset(10, 232),
        Offset(4, 252),
        Offset(4, 270),
        Offset(0, 290),
        Offset(0, 310),
        Offset(4, 328),
        Offset(10, 346),
        Offset(20, 358),
        Offset(35, 368),
        Offset(55, 375),
        Offset(70, 384),
        Offset(90, 391),
        Offset(110, 394),
        Offset(130, 391),
        Offset(150, 384),
        Offset(140, 384),
        Offset(135, 411),
        Offset(130, 431),
        Offset(130, 446),
        Offset(130, 463),
        Offset(135, 480),
        Offset(140, 491),
        Offset(147, 506),
        Offset(155, 520),
        Offset(165, 534),
        Offset(170, 554),
        Offset(187, 554),
        Offset(205, 564),
        Offset(220, 574),
        Offset(240, 580),
      ];
    } else if (nivel == 2) {
      posX = 140;
      posY = 40;

      holeX = 150;
      holeY = 540;

      obstaculos = [
        // inicio abierto
        Offset(80, 120),
        Offset(200, 120),

        // paredes
        Offset(80, 160),
        Offset(200, 160),
        Offset(80, 200),
        Offset(200, 200),

        // curva derecha
        Offset(120, 200),
        Offset(160, 200),

        // subir
        Offset(160, 160),

        // curva izquierda
        Offset(120, 160),

        // segunda parte
        Offset(80, 260),
        Offset(200, 260),

        Offset(120, 300),
        Offset(160, 300),

        Offset(120, 340),
        Offset(160, 340),

        // final
        Offset(120, 420),
        Offset(160, 420),
      ];
    }
  }

  List<Offset> obstaculos = [];
  @override
  void initState() {
    super.initState();

    cargarNivel(); // carga el nivel actual

    // escuchar el sensor
    accelerometerEventStream().listen((AccelerometerEvent event) {
      tiltX = event.x;
      tiltY = event.y;
    });

    // loop de animación constante
    Timer.periodic(const Duration(milliseconds: 16), (timer) {
      if (juegoTerminado || esperandoInicio) return;

      setState(() {
        posX -= tiltX * 0.8;
        posY += tiltY * 0.8;

        posX = posX.clamp(0, 320);
        posY = posY.clamp(0, 600);

        verificarColisiones();
      });
    });

    iniciarCuentaRegresiva();
  }

  void iniciarCuentaRegresiva() {
    esperandoInicio = true;
    contador = 3;

    Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        contador--;

        if (contador == 0) {
          esperandoInicio = false;
          timer.cancel();
        }
      });
    });
  }

  void verificarColisiones() {
    // verificar meta primero
    if ((posX - holeX).abs() < 30 && (posY - holeY).abs() < 30) {
      estado = "¡Ganaste!";
      juegoTerminado = true;

      animarVictoria();
      nivel++;

      return;
    }

    // verificar llantas
    for (var o in obstaculos) {
      if ((posX - o.dx).abs() < 20 && (posY - o.dy).abs() < 20) {
        estado = "Perdiste";
        juegoTerminado = true;
        return;
      }
    }
  }

  void animarVictoria() {
    animandoVictoria = true;

    setState(() {
      posX = holeX + 5;
      posY = holeY + 5;
      escalaCasco = 0.2;
      opacidadCasco = 0.0;
    });
  }

  void reiniciar() {
    if (nivel > 2) {
      nivel = 1;
    }

    cargarNivel();

    setState(() {
      estado = "";
      juegoTerminado = false;

      escalaCasco = 1.0;
      opacidadCasco = 1.0;
      animandoVictoria = false;
    });

    iniciarCuentaRegresiva();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Container(
        color: Colors.amber[200],
        child: Stack(
          children: [
            Positioned(
              top: 20,
              right: 20,
              child: Text(
                "Nivel $nivel",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
            ),

            Positioned(
              left: holeX,
              top: holeY,
              child: Column(
                children: [Image.asset("assets/images/meta.png", width: 50)],
              ),
            ),

            ...obstaculos.map(
              (o) => Positioned(
                left: o.dx,
                top: o.dy,
                child: Image.asset("assets/images/llanta.png", width: 40),
              ),
            ),
            Positioned(
              left: posX,
              top: posY,
              child: AnimatedScale(
                scale: escalaCasco,
                duration: const Duration(milliseconds: 500),
                child: AnimatedOpacity(
                  opacity: opacidadCasco,
                  duration: const Duration(milliseconds: 500),
                  child: Image.asset(
                    "assets/images/carro.png",
                    width: 50,
                    height: 50,
                  ),
                ),
              ),
            ),

            Positioned(
              bottom: 20,
              left: 20,
              child: Text(
                estado,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
            ),

            if (esperandoInicio)
              Center(
                child: Text(
                  "$contador",
                  style: const TextStyle(
                    fontSize: 90,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ),
            if (juegoTerminado)
              Center(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        estado == "¡Ganaste!" ? "¡Victoria!" : "Perdiste",
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 15),
                      ElevatedButton(
                        onPressed: reiniciar,
                        child: Text(
                          estado == "¡Ganaste!"
                              ? "Volver a jugar"
                              : "Intentar otra vez",
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
