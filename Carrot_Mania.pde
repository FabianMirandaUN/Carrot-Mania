import ddf.minim.*;
import ddf.minim.analysis.*;
import ddf.minim.effects.*;
import ddf.minim.signals.*;
import ddf.minim.spi.*;
import ddf.minim.ugens.*;
//////////////VERSIÓN ADECUADA ARDUINO 
import controlP5.*;
import processing.serial.*;

Serial arduino; // Objeto para la comunicación serie
int posX, posY; // Coordenadas del cuadro

int modoIR=0;
int burbujasGeneradas=0;

int lastButtonState = 1; // Estado previo del botón (1 = no presionado)
//version con ARDUINO
ControlP5 cp5;
int filas = 8;
int columnas = 8;
int tamañoBurbuja;
int burbujasExplotadas = 0;
int[][] burbujas;
boolean[][] explotadas;
int[] dx = {-1, 1, 0, 0};
int[] dy = {0, 0, -1, 1};
int tiempoTotal; // Tiempo total en segundos
int timeLeft; // Tiempo restante
boolean tiempoAgotado;// Controla si el tiempo se ha agotado
int ultimoTiempo; // Para controlar el tiempo en la cuenta regresiva

Minim minim;
AudioPlayer explosionSonido, musicaFondo; //AudioPlayer es una clase de Minim diseñada para cargar y reproducir sonidos.

Slider slfilas, slcolumnas;
PImage imagenSalir;
PImage imagenPerder;
PImage felici;
PImage imagenMenuIR;
PImage imagenBurbuja;
PImage imagenBotonInicio;
PImage imagenPantallaInicio;
PImage imagenFondo;
PImage imagenFondoConfiguracion;
PImage imagenMenuModos; // Imagen del menú de modos
PImage imagenBotonModoJuego1;
PImage imagenBotonModoJuego2;
PImage imagenBotonModoJuego3;
PImage imagenRetroceder;
PImage imagenBurbujaAzul;
PImage imagenBurbujaMorada;
PImage imagenBurbujaRosada;
PImage imagenBurbujaAmarilla;
PImage conejo;
boolean juegoIniciado = true;
boolean menuIR = false;
boolean pantallaConfiguracion = false; // Indica si estamos en la pantalla de configuración
boolean mostrarMenuModos = false; // Flag para saber si mostrar el menú de modos
boolean modo1=false, modo2=false, modo3=false;
boolean ganaste=false;
boolean perdiste = false; 
boolean salir=false; 

// Ajustes para centrar la cuadrícula
int espacioEntreBurbujas = 10;
int anchoCuadricula, altoCuadricula;
int margenX, margenY;
  int cc = 0;
// Explosiones y partículas
int maxExplosiones = 10;
float[] explosionX = new float[maxExplosiones];
float[] explosionY = new float[maxExplosiones];
float[] radioExplosion = new float[maxExplosiones];
float[] radioMaxExplosion = new float[maxExplosiones];
boolean[] explosionActiva = new boolean[maxExplosiones];

int maxParticulas = 1000;
float[] particulaX = new float[maxParticulas];
float[] particulaY = new float[maxParticulas];
float[] velocidadXParticula = new float[maxParticulas];
float[] velocidadYParticula = new float[maxParticulas];
int[] vidaParticula = new int[maxParticulas];
boolean[] particulaActiva = new boolean[maxParticulas];
PFont labelFont, inputFont;
PFont fuentecont;

void setup() {
  fullScreen();
  posX = width / 2;
  posY = height / 2;

  // Conecta al puerto serie del Arduino
  // Inicializa Minim
  minim = new Minim(this);
  // Carga el sonido de explosión
  explosionSonido = minim.loadFile("explosion.mp3");
  // Carga la música de fondo
  musicaFondo = minim.loadFile("musica1.mp3");
  musicaFondo.loop(); // Reproduce en bucle
  musicaFondo.setGain(-10); // Para ajustar el volumen del sonido
  conejo = loadImage("conejo.png");
  imagenMenuIR = loadImage("menu_it_rec.png");
  imagenBurbuja = loadImage("bubble.png");
  imagenPantallaInicio = loadImage("home_page.png");
  imagenBotonInicio = loadImage("start_button.png");
  imagenFondo = loadImage("background.jpg");
  imagenFondoConfiguracion = loadImage("config_background.jpg");
  imagenMenuModos = loadImage("menu_modos.png");
  imagenBotonModoJuego1 = loadImage("iniciargame1.png");
  imagenBotonModoJuego2 = loadImage("iniciargame2.png");
  imagenBotonModoJuego3 = loadImage("iniciargame3.png");
  imagenRetroceder = loadImage("retrobutton.png");
  imagenBurbujaAzul = loadImage("azul.png");
  imagenBurbujaMorada = loadImage("morada.png");
  imagenBurbujaRosada = loadImage("rosada.png");
  imagenBurbujaAmarilla = loadImage("amarilla.png");
  felici = loadImage("felicidades.png");
  imagenSalir = loadImage("salir.png");
  imagenPerder = loadImage("perdiste.png");

  cp5 = new ControlP5(this);
  labelFont = createFont("Arial", 24);  // Para los labels
  inputFont = createFont("SansSerif", 30);  // Para los campos de entrada
  fuentecont = createFont("Serif", 5); // Puedes usar tu propia fuente .vlw con loadFont("nombre.vlw");

  slfilas = cp5.addSlider("filasSlider")
    .setPosition((int)(width * 0.2), (int)(height * 0.45))
    .setSize((int)(width * 0.6), 50)
    .setRange(3, 20) // Rango de 3 a 20 filas
    .setValue(filas) // Valor inicial
    .setFont(labelFont)
    .setLabelVisible(false) // Ocultar la etiqueta automática
    .hide();

  slcolumnas = cp5.addSlider("columnasSlider")
    .setPosition((int)(width * 0.2), (int)(height * 0.6))
    .setSize((int)(width * 0.6), 50)
    .setRange(3, 30) // Rango de 3 a 30 columnas
    .setValue(columnas) // Valor inicial
    .setFont(labelFont)
    .setLabelVisible(false) // Ocultar la etiqueta automática
    .hide();

  cp5.addButton("aceptarConfiguracion")
    .setPosition((int)(width * 0.5 - width * 0.1), (int)(height * 0.8)) // Centrado horizontalmente, un poco más abajo
    .setSize((int)(width * 0.2), (int)(height * 0.1))                   // Proporciones del tamaño
    .setLabel("Aceptar")
    .setFont(inputFont)
    .hide();

  cp5.addButton("iniciarJuego")
    .setPosition(600, 500)
    .setSize(200, 70)
    .setLabel("Iniciar Juego")
    .setFont(inputFont)
    .hide(); // El botón está oculto hasta que se necesite mostrarlo

  inicializarExplosiones();
  inicializarParticulas();
  calcularTamañoBurbuja();
  burbujas = new int[filas][columnas];
  llenarBurbujas();
}
void loop (){
  try {
  String portName = Serial.list()[0]; // Ajusta el índice si no es el puerto correcto
  arduino = new Serial(this, portName, 9600);
  cc = 1;
  } catch (ArrayIndexOutOfBoundsException e){
    System.out.println("No hay arduino");
    cc = 0;
  } catch (RuntimeException e){
    System.out.println("Conectando arduino");
  }
}
void draw() {
    loop();
    int size = tamañoBurbuja;  // Tamaño del conejo
  if (juegoIniciado) {
    image(imagenPantallaInicio, 0, 0, width, height);
    dibujarBotonInicio();
    dibujarBotonSalir();
  } else if (menuIR) {//aqui va el menu it rev
    dibujarPantallaMenuIR();
    dibujarBotonRetroceder();
    dibujarBotonSalir();
  } else if (pantallaConfiguracion) {
    dibujarPantallaConfiguracion();
    dibujarBotonRetroceder();
    dibujarBotonSalir();
    cp5.get(Button.class, "aceptarConfiguracion").show();
    slfilas.show();
    slcolumnas.show();
  } else if (mostrarMenuModos) {
    slfilas.hide();
    slcolumnas.hide();
    cp5.get(Button.class, "aceptarConfiguracion").hide(); // Ocultar el botón de aceptar
    image(imagenMenuModos, 0, 0, width, height);
    dibujarBotonRetroceder();
    dibujarBotonSalir();

    // Ajustar tamaño y posiciones de los botones de manera relativa
    int botonAncho = (int)(width * 0.09); // 15% del ancho de la pantalla
    int botonAlto = (int)(height * 0.15); // 15% de la altura de la pantalla
    // Calcular las posiciones de los botones (centrados y distribuidos)
    int x1 = (int)(width * 0.16);  // 20% del ancho de la pantalla
    int y1 = (int)(height * 0.32); // 30% de la altura de la pantalla
    int x2 = (int)(width * 0.46);  // 50% del ancho de la pantalla
    int y2 = y1;
    int x3 = (int)(width * 0.74);  // 80% del ancho de la pantalla
    int y3 = y1;
    // Dibujar los botones con las nuevas posiciones y tamaños
    image(imagenBotonModoJuego1, x1, y1, botonAncho, botonAlto);
    image(imagenBotonModoJuego2, x2, y2, botonAncho, botonAlto);
    image(imagenBotonModoJuego3, x3, y3, botonAncho, botonAlto);
  } else if (modo1) {
    image(imagenFondo, 0, 0, width, height);
    dibujarBotonRetroceder(); 
    switch(modoIR){
    case 1:
      dibujarCuadricula();
      actualizarExplosiones();
      dibujarExplosiones();
      actualizarParticulas();
      dibujarParticulas();
    break; 
    case 2: 
      dibujarCuadriculaRecursiva(0,0);
      actualizarExplosionesRecursiva(0);
      dibujarExplosionesRecursiva(0);
      actualizarParticulasRecursiva(0);
      dibujarParticulasRecursiva(0);
    break;
    }
    mostrarPuntuacion();
    if(burbujasGeneradas==burbujasExplotadas){
      modo1=false; 
      ganaste=true;
    }
  } else if (modo2) {
    image(imagenFondo, 0, 0, width, height);
    dibujarBotonRetroceder();
    switch(modoIR){
    case 1:
      dibujarCuadricula2();
      actualizarExplosiones();
      dibujarExplosiones();
      actualizarParticulas();
      dibujarParticulas();
    break; 
    case 2: 
      dibujarCuadricula2Recursivo(0,0);
      actualizarExplosionesRecursiva(0);
      dibujarExplosionesRecursiva(0);
      actualizarParticulasRecursiva(0);
      dibujarParticulasRecursiva(0);
    break;
    }
    mostrarPuntuacion();
    if(burbujasGeneradas==burbujasExplotadas){
      modo2=false; 
      ganaste=true;
    }
  } else if (modo3) {
    image(imagenFondo, 0, 0, width, height);
    dibujarBotonRetroceder();  
    switch(modoIR){
    case 1:
      dibujarCuadricula();
      actualizarExplosiones();
      dibujarExplosiones();
      actualizarParticulas();
      dibujarParticulas();
    break; 
    case 2: 
      dibujarCuadriculaRecursiva(0,0);
      actualizarExplosionesRecursiva(0);
      dibujarExplosionesRecursiva(0);
      actualizarParticulasRecursiva(0);
      dibujarParticulasRecursiva(0);
    break;
    }
    mostrarPuntuacion();
    mostrarCuentaRegresiva();
    if(burbujasGeneradas==burbujasExplotadas){
      modo3=false; 
      ganaste=true;
    } 
  } else if (ganaste){
    image(felici, 0, 0, width, height);
    dibujarBotonRetroceder();
  } 
  
  // Dibujar la cuadrícula y el cursor
  if ((modo1 || modo2 || modo3) & cc == 1) {
    image(conejo, posX - size / 2, posY - size / 2, tamañoBurbuja, tamañoBurbuja);
  }
}
void serialEvent(Serial myPort) {
  try{
  // Leer los datos enviados por el Arduino
  String data = myPort.readStringUntil('\n');
  if (data != null) {
    data = trim(data); // Eliminar espacios en blanco
    String[] values = split(data, ',');

    if (values.length == 3) {
      int xValue = int(values[0]);
      int yValue = int(values[1]);
      int buttonState = int(values[2]);

      // Mapear valores del joystick (e.g., 0-1023) a las coordenadas de la pantalla
      posX = int(map(xValue, 0, 1023, 0, width));
      posY = int(map(yValue, 0, 1023, 0, height));

      // Simular un clic del mouse cuando el botón está presionado
      if (buttonState == 0) {
        if (modo1) {
          int columna = (posX - margenX) / (tamañoBurbuja + espacioEntreBurbujas);
          int fila = (posY - margenY) / (tamañoBurbuja + espacioEntreBurbujas);
          if (columna >= 0 && columna < columnas && fila >= 0 && fila < filas && burbujas[fila][columna] == 1) {//Puede ser 0, 1
           
            switch(modoIR){
              case 1:
                propagarExplosion(fila, columna, burbujas[fila][columna]);
              break;
              case 2: 
                propagarExplosionRecursiva(fila, columna, burbujas[fila][columna]);
              break;
            }
          }
        } else if (modo2) {
          int columna = (posX - margenX) / (tamañoBurbuja + espacioEntreBurbujas);
          int fila = (posY - margenY) / (tamañoBurbuja + espacioEntreBurbujas);
          if (columna >= 0 && columna < columnas && fila >= 0 && fila < filas && burbujas[fila][columna] !=0) {//diferente de cero, puede ser 1, 2, 3, 4
            switch(modoIR){
              case 1:
                propagarExplosion(fila, columna, burbujas[fila][columna]);
              break;
              case 2: 
                propagarExplosionRecursiva(fila, columna, burbujas[fila][columna]);
              break;
            }
          }
        } else if (modo3) {
          int columna = (posX - margenX) / (tamañoBurbuja + espacioEntreBurbujas);
          int fila = (posY - margenY) / (tamañoBurbuja + espacioEntreBurbujas);
          if (columna >= 0 && columna < columnas && fila >= 0 && fila < filas && burbujas[fila][columna] !=0) {
            if (!tiempoAgotado) {
              switch(modoIR){
              case 1:
                propagarExplosion(fila, columna, burbujas[fila][columna]);
              break;
              case 2: 
                propagarExplosionRecursiva(fila, columna, burbujas[fila][columna]);
              break;
            }
            }
          }
        }
      }
    }
  }
  } catch(ArrayIndexOutOfBoundsException e){
      System.out.println("No hay arduino");
  }
}
void mousePressed() {
  if (mouseX > width/50 && mouseX < width/50 + width/15 && mouseY > height/30 && mouseY < height/30 + width/15) {
    manejarRetroceso();
    burbujasExplotadas = 0;
  }
  if(mouseX > width-width/11 && mouseX < width - width/11 + width/15 && mouseY > height/30 && mouseY < height/30 + width/15 && !modo1 && !modo2 && !modo3){
    exit();
  }
  if (juegoIniciado) {
    if (mouseX > width/2-width/9.6 && mouseX < width/2-width/9.6+(width/4.8) && mouseY > height/2 + height/6 && mouseY < height/2 + height/6 + height/8.3 ) {
      juegoIniciado = false;
      menuIR = true;
      System.out.println("inicioooooo");
    }
  } else if (menuIR) {
    if (mouseX > width/4.8 &&   mouseX < width/4.8+ width/3.84 && mouseY > height/2.7 && mouseY < height/2.7+ height/6.75) {
      modoIR=1;
      pantallaConfiguracion=true;
      menuIR=false;
    } else if (mouseX > width/1.84  && mouseX < width/1.84 + width/3.84 && mouseY > height/2.7 && mouseY < height/2.7 + height/6.75) {
      modoIR=2;
      pantallaConfiguracion=true;
      menuIR=false;
    }
  } else if (mostrarMenuModos) {
    //Para seleccionar el modo de juego
    if (mouseX > width/6 && mouseX < width/6+ width/12.8 && mouseY > height/3.08 && mouseY < height/3.08 +height/ 7.2) {
      mostrarMenuModos = false;
      modo1=true;
      calcularTamañoBurbuja();
      switch(modoIR){
        case 1:
          inicializarExplosiones();//Para que se reinicie siempre
          inicializarParticulas();
          burbujasGeneradas=0;
          llenarBurbujas();
        break;
        case 2: 
          inicializarExplosionesRecursiva(0);//Para que se reinicie siempre
          inicializarParticulasRecursiva(0);
          burbujasGeneradas=0;
          llenarBurbujasRecursivo(0,0);
        break;
      }
    }
    if (mouseX > width/2.15 && mouseX < width/2.15 + width/12 && mouseY > height/3.08 && mouseY < height/3.08 + height/ 7.2) {
      mostrarMenuModos = false;
      modo2=true;
      calcularTamañoBurbuja();
      switch(modoIR){
        case 1:
          inicializarExplosiones();
          inicializarParticulas();
          burbujasGeneradas=0;
          llenarBurbujas2();
        break;
        case 2: 
          burbujasGeneradas=0;
          llenarBurbujasRecursivoModo2(0,0);
          inicializarExplosionesRecursiva(0);
          inicializarParticulasRecursiva(0);
          
        break;
      }
    }
    if (mouseX > width/1.34 && mouseX < width/1.34 + width/12.8 && mouseY > height/3.08 && mouseY < height/3.08 +height/ 7.2) {
      mostrarMenuModos = false;
      modo3=true;
      calcularTamañoBurbuja();
      burbujas = new int[filas][columnas];
      switch(modoIR){
        case 1://Para que se reinicie siempre
          inicializarExplosiones();
          inicializarParticulas();
          burbujasGeneradas=0;
          llenarBurbujas();
        break;
        case 2: 
          inicializarExplosionesRecursiva(0);//Para que se reinicie siempre
          inicializarParticulasRecursiva(0);
          burbujasGeneradas=0;
          llenarBurbujasRecursivo(0,0);
        break;
      }
    }
  } else if (modo1) {
    int columna = (mouseX - margenX) / (tamañoBurbuja + espacioEntreBurbujas);
    int fila = (mouseY - margenY) / (tamañoBurbuja + espacioEntreBurbujas);
    if (columna >= 0 && columna < columnas && fila >= 0 && fila < filas && burbujas[fila][columna] == 1) {//Puede ser 0, 1
      switch(modoIR){
        case 1:
          propagarExplosion(fila, columna, burbujas[fila][columna]);
        break;
        case 2: 
          propagarExplosionRecursiva(fila, columna, burbujas[fila][columna]);
        break;
      }
    }
  } else if (modo2) {
    
    int columna = (mouseX - margenX) / (tamañoBurbuja + espacioEntreBurbujas);
    int fila = (mouseY - margenY) / (tamañoBurbuja + espacioEntreBurbujas);
    if (columna >= 0 && columna < columnas && fila >= 0 && fila < filas && burbujas[fila][columna] !=0) {//diferente de cero, puede ser 1, 2, 3, 4
      switch(modoIR){
        case 1:  
          propagarExplosion(fila, columna, burbujas[fila][columna]);
        break;
        case 2:
          propagarExplosionRecursiva(fila, columna, burbujas[fila][columna]);
        break;
      }
    }
  } else if (modo3) {
    int columna = (mouseX - margenX) / (tamañoBurbuja + espacioEntreBurbujas);
    int fila = (mouseY - margenY) / (tamañoBurbuja + espacioEntreBurbujas);
    if (columna >= 0 && columna < columnas && fila >= 0 && fila < filas && burbujas[fila][columna] !=0) {
      if (!tiempoAgotado) {
        switch(modoIR){
         case 1:
          propagarExplosion(fila, columna, burbujas[fila][columna]);
        break;
        case 2: 
          propagarExplosionRecursiva(fila, columna, burbujas[fila][columna]);
        break;
        }
      }
    }
  }
}

void aceptarConfiguracion() {
  filas = (int) cp5.get(Slider.class, "filasSlider").getValue();
  columnas = (int) cp5.get(Slider.class, "columnasSlider").getValue();

  tiempoTotal = filas/2 * columnas / 2; // Ajusta esta fórmula para el tiempo deseado
  timeLeft = tiempoTotal;
  tiempoAgotado = false;

  // Recalcular y actualizar la configuración del juego
  calcularTamañoBurbuja();
  burbujas = new int[filas][columnas];
  llenarBurbujas();

  // Cambiar a otra pantalla o cerrar configuración
  pantallaConfiguracion = false;
  mostrarMenuModos = true;
  //adivinar
  ultimoTiempo = millis();
}

void calcularTamañoBurbuja() {
  //se busca el valor más pequeño
  int tamañoBurbujaHorizontal = (int)(width - width * 0.2) / columnas;
  int tamañoBurbujaVertical = (int)(height - height * 0.2) / filas;
  if (tamañoBurbujaHorizontal < tamañoBurbujaVertical) {
    tamañoBurbuja = tamañoBurbujaHorizontal;
  } else {
    tamañoBurbuja = tamañoBurbujaVertical;
  }
  anchoCuadricula = columnas * (tamañoBurbuja + espacioEntreBurbujas) - espacioEntreBurbujas;
  altoCuadricula = filas * (tamañoBurbuja + espacioEntreBurbujas) - espacioEntreBurbujas;
  margenX = (width - anchoCuadricula + width/20) / 2;
  margenY = (height - altoCuadricula) / 2;
}

void dibujarBotonSalir(){
  image(imagenSalir, width-width/11, height/30,width/15, width/15);
}

void dibujarBotonInicio() {
  image(imagenBotonInicio, width/2-width/9.6, height/2 + height/6, width/4.8, height/8.3);
}

void dibujarBotonRetroceder() {
  image(imagenRetroceder, width/50, height/30, width/15, width/15);
}

void dibujarPantallaMenuIR() {
  image(imagenMenuIR, 0, 0, width, height);
}

void dibujarPantallaConfiguracion() {
  image(imagenFondoConfiguracion, 0, 0, width, height);
  cp5.draw();

  // Mostrar valores enteros cerca de los sliders
  fill(0);
  textAlign(LEFT, CENTER);
  textSize(25);
  fill(255);
  text("Filas: " + (int) cp5.get(Slider.class, "filasSlider").getValue(), width * 0.2, height * 0.43);
  text("Columnas: " + (int) cp5.get(Slider.class, "columnasSlider").getValue(), width * 0.2, height * 0.58);
}

void llenarBurbujas() {
  for (int i = 0; i < filas; i++) {
    for (int j = 0; j < columnas; j++) {
      if (random(1) < 0.3) {//aqui es donde se determina la probabilidad de las burbujas
        burbujas[i][j] = 1;
        burbujasGeneradas++;
      } else {
        burbujas[i][j] = 0;
      }
    }
  }
}

void llenarBurbujasRecursivo(int i, int j) {
  // Caso base: si hemos procesado todas las filas y columnas, terminamos la recursión
  if (i >= filas) {
    return;
  }
  // Asignar un valor a la celda actual
  if (random(1) < 0.3) {
        burbujas[i][j] = 1;
        burbujasGeneradas++;
      } else {
        burbujas[i][j] = 0;
      }

  // Moverse a la siguiente columna
  if (j < columnas - 1) {
    llenarBurbujasRecursivo(i, j + 1);
  } else {
    // Si llegamos al final de la fila, pasamos a la siguiente fila y comenzamos desde la primera columna
    llenarBurbujasRecursivo(i + 1, 0);
  }
}


void manejarRetroceso() {
  if (!juegoIniciado && menuIR) {
    juegoIniciado=true;
    menuIR=false;
  } else if (!menuIR && pantallaConfiguracion) {
    menuIR=true;
    pantallaConfiguracion=false;
    cp5.get(Button.class, "aceptarConfiguracion").hide();
    slfilas.hide();
    slcolumnas.hide();
  } else if (!pantallaConfiguracion && mostrarMenuModos) {
    pantallaConfiguracion = true;
    cp5.get(Button.class, "aceptarConfiguracion").show();
    slfilas.show();
    slcolumnas.show();
    mostrarMenuModos=false;
  } else if (!mostrarMenuModos && modo1) {
    mostrarMenuModos = true;
    modo1=false;
  } else if (!mostrarMenuModos && modo2) {
    mostrarMenuModos = true;
    modo2=false;
  } else if (!mostrarMenuModos && modo3) {
    mostrarMenuModos = true;
    modo3=false;
  } else if(!mostrarMenuModos && ganaste) {
    mostrarMenuModos=true;
    ganaste=false;
  } 
}

void explotarBurbuja(int fila, int columna) {
  float x = margenX + columna * (tamañoBurbuja + espacioEntreBurbujas) + tamañoBurbuja / 2;
  float y = margenY + fila * (tamañoBurbuja + espacioEntreBurbujas) + tamañoBurbuja / 2;

  explosionSonido.play(); // Reproduce el sonido
  explosionSonido.rewind(); // Devuelve el sonido al inicio

  crearExplosion(x, y, 50);

  for (int i = 0; i < 10; i++) {
    crearParticula(x, y);
  }

}

void explotarBurbujaRecursivo(int fila, int columna) {
   float x = margenX + columna * (tamañoBurbuja + espacioEntreBurbujas) + tamañoBurbuja / 2;
  float y = margenY + fila * (tamañoBurbuja + espacioEntreBurbujas) + tamañoBurbuja / 2;
  
  explosionSonido.play(); // Reproduce el sonido
  explosionSonido.rewind(); // Devuelve el sonido al inicio

  crearExplosionRecursiva(x, y, 50, 0);

  RecursionCrearParticula(x, y, 0);

}

//Solo se hace necesaria en la recursiva
void RecursionCrearParticula(float x, float y, int i) { //Es el reemplazo del ciclo
  if (i >= 10) { //Si alcanza el máximo de particulas, termina la recursión
    return;
  }
  crearParticulaRecursiva(x, y, 0);
  RecursionCrearParticula(x, y, i+1);
}

void propagarExplosion(int fila, int columna, int valor) {
  // Si la celda inicial no es válida, no hacemos nada.
  if (fila < 0 || fila >= filas || columna < 0 || columna >= columnas || burbujas[fila][columna] != valor) {
    return;
  }

  // Arreglos para simular una pila
  int maxSize = filas * columnas; // Tamaño máximo de la pila
  int[] pilaFilas = new int[maxSize];
  int[] pilaColumnas = new int[maxSize];
  int tope = 0; // Apunta al siguiente espacio libre en la pila

  // Empujar la celda inicial a la pila
  pilaFilas[tope] = fila;
  pilaColumnas[tope] = columna;
  tope++;

  // Mientras haya celdas en la pila
  while (tope > 0) {
    // Sacar la celda del tope de la pila
    tope--;
    int f = pilaFilas[tope];
    int c = pilaColumnas[tope];

    // Validar si está dentro de los límites y si tiene el valor objetivo
    if (f >= 0 && f < filas && c >= 0 && c < columnas && burbujas[f][c] == valor) {
      // "Explotar" la burbuja actual
      burbujas[f][c] = 0;
      burbujasExplotadas++;
      explotarBurbuja(f, c);

      // Empujar las celdas adyacentes a la pila
      pilaFilas[tope] = f - 1;
      pilaColumnas[tope] = c;
      tope++; // Arriba
      pilaFilas[tope] = f + 1;
      pilaColumnas[tope] = c;
      tope++; // Abajo
      pilaFilas[tope] = f;
      pilaColumnas[tope] = c - 1;
      tope++; // Izquierda
      pilaFilas[tope] = f;
      pilaColumnas[tope] = c + 1;
      tope++; // Derecha
    }
  }
}

void propagarExplosionRecursiva(int fila, int columna, int valor) {// selecciona las burbujas a explotar en el modo recursivo 
  // Verificar límites y si el valor de la celda coincide
  if (fila < 0 || fila >= filas || columna < 0 || columna >= columnas || burbujas[fila][columna] != valor) {
    return;
    //ya no se hace necesaria una segunda validación como en el código iterativo
  }

  // "Explotar" la burbuja actual
  burbujas[fila][columna] = 0;
  burbujasExplotadas++;
  explotarBurbujaRecursivo(fila, columna);

  // Propagar la explosión a las celdas adyacentes
  propagarExplosionRecursiva(fila - 1, columna, valor); // Arriba
  propagarExplosionRecursiva(fila + 1, columna, valor); // Abajo
  propagarExplosionRecursiva(fila, columna - 1, valor); // Izquierda
  propagarExplosionRecursiva(fila, columna + 1, valor); // Derecha
}

void inicializarExplosiones() {
  for (int i = 0; i < maxExplosiones; i++) {
    explosionActiva[i] = false;
  }
}

void inicializarExplosionesRecursiva(int i) {
  // Caso base: si i alcanza el número máximo de explosiones, termina la recursión
  if (i >= maxExplosiones) {
    return;
  }
  // Desactivar la explosión en el índice i
  explosionActiva[i] = false;
  // Llamar recursivamente para la siguiente explosión
  inicializarExplosionesRecursiva(i + 1);
}

void inicializarParticulas() {
  for (int i = 0; i < maxParticulas; i++) {
    particulaActiva[i] = false;
  }
}

void inicializarParticulasRecursiva(int i) {
  // Caso base: si i alcanza el número máximo de partículas, termina la recursión
  if (i >= maxParticulas) {
    return;
  }
  // Desactivar la partícula en el índice i
  particulaActiva[i] = false;
  // Llamar recursivamente para la siguiente partícula
  inicializarParticulasRecursiva(i + 1);
}

void actualizarExplosiones() {
  for (int i = 0; i < maxExplosiones; i++) {
    if (explosionActiva[i]) {
      radioExplosion[i] += 5;
      if (radioExplosion[i] >= radioMaxExplosion[i]) {
        explosionActiva[i] = false;
      }
    }
  }
}

void actualizarExplosionesRecursiva(int i) {
  // Verificar si hemos procesado todas las explosiones
  if (i >= maxExplosiones) {
    return; // Caso base: termina la recursión
  }
  // Actualizar la explosión si está activa
  if (explosionActiva[i]) {
    radioExplosion[i] += 5;
    // Desactivar la explosión si ha alcanzado el radio máximo
    if (radioExplosion[i] >= radioMaxExplosion[i]) {
      explosionActiva[i] = false;
    }
  }
  // Llamar recursivamente para la siguiente explosión
  actualizarExplosionesRecursiva(i + 1);
}

void actualizarParticulas() {
  for (int i = 0; i < maxParticulas; i++) {
    if (particulaActiva[i]) {
      particulaX[i] += velocidadXParticula[i];
      particulaY[i] += velocidadYParticula[i];
      vidaParticula[i]--;
      if (vidaParticula[i] <= 0) {
        particulaActiva[i] = false;
      }
    }
  }
}

void actualizarParticulasRecursiva(int i) {
  // Verificar si hemos procesado todas las partículas
  if (i >= maxParticulas) {
    return; // Caso base: termina la recursión
  }
  // Actualizar la partícula si está activa
  if (particulaActiva[i]) {
    particulaX[i] += velocidadXParticula[i];
    particulaY[i] += velocidadYParticula[i];
    vidaParticula[i]--;

    // Desactivar la partícula si su vida llega a 0
    if (vidaParticula[i] <= 0) {
      particulaActiva[i] = false;
    }
  }
  // Llamar recursivamente para la siguiente partícula
  actualizarParticulasRecursiva(i + 1);
}

void dibujarExplosiones() {
  for (int i = 0; i < maxExplosiones; i++) {
    if (explosionActiva[i]) {
      noFill();
      stroke(255, 0, 0);
      ellipse(explosionX[i], explosionY[i], radioExplosion[i], radioExplosion[i]);
    }
  }
}

void dibujarExplosionesRecursiva(int i) {
  // Verificar si hemos procesado todas las explosiones
  if (i >= maxExplosiones) {
    return; // Caso base: termina la recursión
  }

  // Dibujar la explosión si está activa
  if (explosionActiva[i]) {
    noFill();
    stroke(255, 0, 0);
    ellipse(explosionX[i], explosionY[i], radioExplosion[i], radioExplosion[i]);
  }

  // Llamar recursivamente para la siguiente explosión
  dibujarExplosionesRecursiva(i + 1);
}

void dibujarParticulas() {
  for (int i = 0; i < maxParticulas; i++) {
    if (particulaActiva[i]) {
      fill(255, 255, 0);
      noStroke();
      ellipse(particulaX[i], particulaY[i], 10, 10);
    }
  }
}

void dibujarParticulasRecursiva(int i) {
  // Verificar si hemos procesado todas las partículas
  if (i >= maxParticulas) {
    return; // Base case: termina la recursión
  }
  if (particulaActiva[i]) {
    fill(255, 255, 0);
    noStroke();
    ellipse(particulaX[i], particulaY[i], 10, 10);
  }
  // Llamar recursivamente para la siguiente partícula
  dibujarParticulasRecursiva(i + 1);
}

void crearExplosion(float x, float y, float radio) {
  boolean explosionCreada=false;
  for (int i = 0; i < maxExplosiones && explosionCreada==false; i++) {
    if (!explosionActiva[i]) {
      explosionX[i] = x;
      explosionY[i] = y;
      radioExplosion[i] = 0;
      radioMaxExplosion[i] = radio;
      explosionActiva[i] = true;
      explosionCreada=true;
    }
  }
}

void crearExplosionRecursiva(float x, float y, float radio, int i2) {
  if (i2 >= maxExplosiones) {
    return; // Salir si ya hemos recorrido todas las posibles explosiones
  }
  if (!explosionActiva[i2]) {
    explosionX[i2] = x;
    explosionY[i2] = y;
    radioExplosion[i2] = 0;
    radioMaxExplosion[i2] = radio;
    explosionActiva[i2] = true;
  } else {
    crearExplosionRecursiva(x, y, radio, i2 + 1); // Llamada recursiva con el siguiente índice
  }
}

void crearParticula(float x, float y) {
  boolean encontrada = false; // para controlar la salida
  for (int i = 0; i < maxParticulas && !encontrada; i++) {
    if (!particulaActiva[i]) {
      particulaX[i] = x;
      particulaY[i] = y;
      velocidadXParticula[i] = random(-5, 5);
      velocidadYParticula[i] = random(-5, 5);
      vidaParticula[i] = 30;
      particulaActiva[i] = true;
      encontrada = true; // Cambia la bandera y permite salir del ciclo
    }
  }
}

void crearParticulaRecursiva(float x, float y, int ii) {
  // Caso base: si hemos recorrido todas las partículas sin encontrar espacio, termina.
  if (ii > maxParticulas) {
    return;
  }
  // Si la partícula actual está inactiva, inicialízala.
  if (!particulaActiva[ii]) {
    particulaX[ii] = x;
    particulaY[ii] = y;
    velocidadXParticula[ii] = random(-5, 5);
    velocidadYParticula[ii] = random(-5, 5);
    vidaParticula[ii] = 30;
    particulaActiva[ii] = true;
    return; // Terminamos después de inicializar una partícula.
  }

  // Llamada recursiva para el siguiente índice.
  crearParticulaRecursiva(x, y, ii + 1);
}

void dibujarCuadricula() {
  for (int i = 0; i < filas; i++) {
    for (int j = 0; j < columnas; j++) {
      int x = margenX + j * (tamañoBurbuja + espacioEntreBurbujas);
      int y = margenY + i * (tamañoBurbuja + espacioEntreBurbujas);

      if (burbujas[i][j] == 1) {
        image(imagenBurbuja, x, y, tamañoBurbuja, tamañoBurbuja);
      }
    }
  }
}

void dibujarCuadriculaRecursiva(int i, int j) {
  // Caso base: Si hemos recorrido todas las filas, terminamos
  if (i >= filas) {
    return;
  }
  // Calcular las coordenadas de la celda actual
  int x = margenX + j * (tamañoBurbuja + espacioEntreBurbujas);
  int y = margenY + i * (tamañoBurbuja + espacioEntreBurbujas);
  // Dibujar la burbuja si está activa
  if (burbujas[i][j] == 1) {
    image(imagenBurbuja, x, y, tamañoBurbuja, tamañoBurbuja);
  }
  // Caso base secundario: Si hemos recorrido todas las columnas de la fila actual
  if (j >= columnas - 1) {
    // Pasar a la siguiente fila y reiniciar columna a 0
    dibujarCuadriculaRecursiva(i + 1, 0);
  } else {
    // Continuar con la siguiente columna en la misma fila
    dibujarCuadriculaRecursiva(i, j + 1);
  }
}

////////////////////////////MODO 2

void llenarBurbujas2() {
  for (int i = 0; i < filas; i++) {
    for (int j = 0; j < columnas; j++) {
      // Generar burbujas aleatoriamente con un 20% de probabilidad de dejar el espacio vacío
      if (random(1) < 0.2) {
        burbujas[i][j] = 0; // Espacio vacío
      } else {
        burbujas[i][j] = (int) random(1, 5); // Colores entre 1 y 4
        burbujasGeneradas++;
      }
    }
  }
}

void llenarBurbujasRecursivoModo2(int i, int j) {//Se llama con (0,0)
  // Caso base: si se completaron todas las filas, detén la recursión
  if (i >= filas) {
    return;
  }
  // Generar burbujas aleatoriamente para la posición actual
  if (random(1) < 0.2) {
    burbujas[i][j] = 0; // Espacio vacío
  } else {
    burbujas[i][j] = (int) random(1, 5); // Colores entre 1 y 4
    burbujasGeneradas++;
  }
  // Avanzar a la siguiente celda
  if (j < columnas - 1) {
    // Seguir llenando en la misma fila
    llenarBurbujasRecursivoModo2(i, j + 1);
  } else {
    // Pasar a la siguiente fila y comenzar desde la primera columna
    llenarBurbujasRecursivoModo2(i + 1, 0);
  }
}

void dibujarCuadricula2() {
  for (int i = 0; i < filas; i++) {
    for (int j = 0; j < columnas; j++) {
      int x = margenX + j * (tamañoBurbuja + espacioEntreBurbujas);
      int y = margenY + i * (tamañoBurbuja + espacioEntreBurbujas);

      // Si hay una burbuja (valor distinto de 0), dibujarla
      if (burbujas[i][j] != 0) {
        PImage burbuja;
        switch(burbujas[i][j]) {
        case 1:
          burbuja=imagenBurbujaAmarilla;
          break;
        case 2:
          burbuja=imagenBurbujaRosada;
          break;
        case 3:
          burbuja=imagenBurbujaAzul;
          break;
        case 4:
          burbuja=imagenBurbujaMorada;
          break;
        default:
          burbuja=null;
          break;
        }
        image(burbuja, x, y, tamañoBurbuja, tamañoBurbuja);
      }
    }
  }
}

void dibujarCuadricula2Recursivo(int i, int j) { //Se llama con (0,0)
  // Caso base: si se completaron todas las filas, detén la recursión
  if (i >= filas) {
    return;
  }

  // Calcular las coordenadas (x, y) de la celda actual
  int x = margenX + j * (tamañoBurbuja + espacioEntreBurbujas);
  int y = margenY + i * (tamañoBurbuja + espacioEntreBurbujas);

  // Si hay una burbuja (valor distinto de 0), dibujarla
  if (burbujas[i][j] != 0) {
    PImage burbuja;
    switch(burbujas[i][j]) {
    case 1:
      burbuja = imagenBurbujaAmarilla;
      break;
    case 2:
      burbuja = imagenBurbujaRosada;
      break;
    case 3:
      burbuja = imagenBurbujaAzul;
      break;
    case 4:
      burbuja = imagenBurbujaMorada;
      break;
    default:
      burbuja = null;
      break;
    }
    // Dibujar la imagen de la burbuja
    image(burbuja, x, y, tamañoBurbuja, tamañoBurbuja);
  }

  // Avanzar a la siguiente celda
  if (j < columnas - 1) {
    // Seguir dibujando en la misma fila
    dibujarCuadricula2Recursivo(i, j + 1);
  } else {
    // Pasar a la siguiente fila y comenzar desde la primera columna
    dibujarCuadricula2Recursivo(i + 1, 0);
  }
}


///////////////////////MODO 3
void mostrarCuentaRegresiva() {
  fill(255, 0, 0);
  textSize(20);

  // Asegúrate de que la posición no se solape con otras líneas
  float yPosition = height * 0.07;  // Ajusta la posición de la cuenta regresiva

  if (!tiempoAgotado) {
    text("Tiempo restante: " + timeLeft + "s", width / 1.25, yPosition);

    // Verifica si ha pasado un segundo
    if (millis() - ultimoTiempo >= 1000) {
      timeLeft--;
      ultimoTiempo = millis();

      // Si el tiempo se agota
      if (timeLeft <= 0) {
        tiempoAgotado = true;
        timeLeft = 0;
      }
    }
  } else {
    text("¡Tiempo agotado!", width / 1.25, yPosition);
  }
}

void mostrarPuntuacion() {
  fill(255, 150);  // 255 para el blanco, 150 para la transparencia
  // Dibujar un rectángulo con bordes redondeados para el puntaje
  float rectWidth = width * 0.21;  // Ancho del recuadro
  float rectHeight = height * 0.025; // Alto del recuadro
  float rectX = width * 0.77;      // Posición X
  float rectY = height * 0.031;     // Posición Y
  float cornerRadius = 20;         // Radio de los bordes redondeados

  // Dibujar el rectángulo con bordes redondeados
  rect(rectX, rectY, rectWidth, rectHeight, cornerRadius);

  // Cambiar el color del texto a negro
  textSize(height * 0.02); // Ajusta el tamaño relativo al alto de la pantalla
  fill(0);
  text("Total de zanahorias recolectadas: " + burbujasExplotadas, width * 0.78, height * 0.04);
}
