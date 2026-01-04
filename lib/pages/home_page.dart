import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class HomePage extends StatelessWidget {
    const HomePage({super.key});


    @override
    State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
    int inst_index = 0;
    

    @override
    Widget build(BuildContext contexxt){
        return Scaffold(
            backgroundColor: const Color(0xFFF8AFC),
            appBar: AppBar(
                backgroundColor: const Color(0xFF0F172A),
                elevation: 0,
                title: Text("Car Rent App",
                style: GoogleFonts.urbanist(
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                ),  
                ),
            )
        )
    }
}