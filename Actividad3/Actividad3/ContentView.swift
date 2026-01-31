//
//  ContentView.swift
//  Actividad3
//
//  Created by Alumno on 30/01/26.
//

import SwiftUI∫∫
/*
 MECÁNICA:
 1. Existe un banco de 12 colores posibles.
 2. En cada ronda, el sistema elige al azar 4 de esos colores.
 3. Uno es la respuesta correcta y los otros 3 son distractores.
 4. El jugador solo ve 4 botones grandes en pantalla.
 */

struct ColorOption: Identifiable {
    let id = UUID()
    let nombre: String
    let color: Color
}

struct ContentView: View {
    
    // 1. BANCO DE COLORES
    let bancoDeColores: [ColorOption] = [
        ColorOption(nombre: "ROJO", color: .red),
        ColorOption(nombre: "AZUL", color: .blue),
        ColorOption(nombre: "VERDE", color: .green),
        ColorOption(nombre: "NARANJA", color: .orange),
        ColorOption(nombre: "MORADO", color: .purple),
        ColorOption(nombre: "AMARILLO", color: .yellow),
        ColorOption(nombre: "ROSA", color: .pink),
        ColorOption(nombre: "GRIS", color: .gray),
        ColorOption(nombre: "NEGRO", color: .black),
        ColorOption(nombre: "MARRÓN", color: .brown),
        ColorOption(nombre: "CIAN", color: .cyan),
        ColorOption(nombre: "MENTA", color: .mint),
        ColorOption(nombre: "ÍNDIGO", color: .indigo)
    ]
    
    // Aquí guardaremos SOLAMENTE los 4 botones de la ronda actual
    @State private var botonesVisibles: [ColorOption] = []
    
    // Variables de juego
    @State private var juegoIniciado = false
    @State private var juegoTerminado = false
    @State private var puntuacion = 0
    @State private var vidas = 3
    @State private var tiempoRestante: CGFloat = 1.0
    
    // Variables del reto visual
    @State private var textoPalabra: String = "ROJO"  // Lo que se lee
    @State private var colorTinta: Color = .blue      // Lo que se ve (la respuesta)
    @State private var respuestaCorrecta: String = "AZUL" // El nombre del color de la tinta
    
    // Animaciones
    @State private var animacionEscala: CGFloat = 1.0
    @State private var animacionShake: CGFloat = 0
    
    // Temporizador
    let timer = Timer.publish(every: 0.05, on: .main, in: .common).autoconnect()
    
    
    var body: some View {
        ZStack {
            Color(UIColor.systemBackground).edgesIgnoringSafeArea(.all)
            
            if !juegoIniciado {
                // PANTALLA DE INICIO
                VStack(spacing: 25) {
                    Text("🎨")
                        .font(.system(size: 80))
                    Text("Master de Colores")
                        .font(.largeTitle)
                        .fontWeight(.black)
                    
                    Text("Lee una cosa, toca otra.")
                        .font(.title3)
                        .foregroundColor(.gray)
                    
                    Button(action: iniciarJuego) {
                        Text("EMPEZAR")
                            .font(.title2)
                            .bold()
                            .padding()
                            .frame(width: 220)
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(20)
                            .shadow(radius: 5)
                    }
                }
            } else if juegoTerminado {
                // PANTALLA GAME OVER
                VStack(spacing: 20) {
                    Text("¡SE ACABÓ!")
                        .font(.largeTitle)
                        .fontWeight(.heavy)
                        .foregroundColor(.red)
                    
                    Text("Puntuación Final")
                        .font(.headline)
                    Text("\(puntuacion)")
                        .font(.system(size: 60, weight: .bold))
                    
                    Button(action: iniciarJuego) {
                        Text("Jugar de Nuevo")
                            .font(.title3)
                            .bold()
                            .padding()
                            .background(Color.green)
                            .foregroundColor(.white)
                            .cornerRadius(15)
                    }
                }
            } else {
                // JUEGO ACTIVO
                VStack {
                    // Marcador superior
                    HStack {
                        HStack(spacing: 5) {
                            ForEach(0..<3) { i in
                                Image(systemName: i < vidas ? "heart.fill" : "heart.slash")
                                    .foregroundColor(.red)
                                    .font(.title3)
                            }
                        }
                        Spacer()
                        Text("Puntos: \(puntuacion)")
                            .font(.title3)
                            .monospacedDigit()
                            .bold()
                    }
                    .padding()
                    
                    // Barra de Tiempo
                    ZStack(alignment: .leading) {
                        Capsule().frame(height: 8).foregroundColor(.gray.opacity(0.3))
                        Capsule().frame(width: UIScreen.main.bounds.width * tiempoRestante * 0.9, height: 8)
                            .foregroundColor(tiempoRestante > 0.3 ? .green : .red)
                            .animation(.linear, value: tiempoRestante)
                    }
                    .padding(.horizontal)
                    
                    Spacer()
                    
                    // EL RETO (La palabra trampa)
                    Text(textoPalabra)
                        .font(.system(size: 50, weight: .black)) // Letra muy gruesa
                        .foregroundColor(colorTinta)
                        // Sombra blanca para que la letra se lea si el color es oscuro
                        .shadow(color: colorTinta == .black ? .gray : .clear, radius: 0, x: 0, y: 0)
                        .shadow(color: .black.opacity(0.1), radius: 2, x: 1, y: 2)
                        .scaleEffect(animacionEscala)
                        .offset(x: animacionShake)
                        .padding()
                    
                    Text("¿De qué color es la tinta?")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                    
                    Spacer()
                    
                    // GRID DE 4 BOTONES
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 15) {
                        ForEach(botonesVisibles) { opcion in
                            Button(action: {
                                verificar(opcion)
                            }) {
                                Text(opcion.nombre)
                                    .font(.title3)
                                    .bold()
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 80)
                                    .background(opcion.color.opacity(0.1))
                                    .foregroundColor(opcion.color)
                                    .cornerRadius(15)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 15)
                                            .stroke(opcion.color, lineWidth: 3)
                                    )
                            }
                        }
                    }
                    .padding()
                }
            }
        }
        .onReceive(timer) { _ in
            gestionarTiempo()
        }
    }
    
    
    func iniciarJuego() {
        puntuacion = 0
        vidas = 3
        tiempoRestante = 1.0
        juegoTerminado = false
        juegoIniciado = true
        nuevaRonda()
    }
    
    func nuevaRonda() {
        // Animación de aparición
        withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
            animacionEscala = 1.4
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            withAnimation { animacionEscala = 1.0 }
        }
        
        tiempoRestante = 1.0
        
        // 1. Elegir la respuesta CORRECTA de entre las 12 opciones
        let correcta = bancoDeColores.randomElement()!
        colorTinta = correcta.color
        respuestaCorrecta = correcta.nombre
        
        // 2. Elegir el TEXTO trampa (debe ser diferente a la respuesta)
        var opcionesTexto = bancoDeColores.filter { $0.nombre != correcta.nombre }
        textoPalabra = opcionesTexto.randomElement()!.nombre
        
        // 3. PREPARAR LOS BOTONES
        // Paso A: Metemos la correcta
        var seleccionFinal = [correcta]
        
        // Paso B: Buscamos 3 distractores del banco
        let posiblesDistractores = bancoDeColores.filter { $0.nombre != correcta.nombre }
        let distractores = posiblesDistractores.shuffled().prefix(3)
        seleccionFinal.append(contentsOf: distractores)
        
        // Paso C: Mezclamos para que la correcta no esté siempre primera
        botonesVisibles = seleccionFinal.shuffled()
    }
    
    func verificar(_ opcion: ColorOption) {
        if opcion.nombre == respuestaCorrecta {
            // Acierto
            puntuacion += 10
            nuevaRonda()
        } else {
            // Fallo
            fallar()
        }
    }
    
    func fallar() {
        // Vibración visual
        withAnimation(.default) { animacionShake = 15 }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            animacionShake = -15
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                animacionShake = 0
                vidas -= 1
                if vidas <= 0 {
                    juegoTerminado = true
                } else {
                    nuevaRonda() // Cambio de ronda aunque el usuario falle para no atascarse
                }
            }
        }
    }
    
    func gestionarTiempo() {
        if juegoIniciado && !juegoTerminado {
            if tiempoRestante > 0 {
                // Cada 50 puntos el tiempo baja un poco más rápido
                let velocidad = 0.005 + (Double(puntuacion / 50) * 0.001)
                tiempoRestante -= velocidad
            } else {
                fallar()
            }
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
