import 'dart:io';
import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:flutter/material.dart';
import 'database_helper.dart';
import 'add_kid_page.dart';
import 'kid_attendance_page.dart';

import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Map<String, dynamic>> kids = [];

  @override
  void initState() {
    super.initState();
    loadKids();
  }

  Future<void> loadKids() async {
    final db = await DatabaseHelper.instance.database;

    final data = await db.query('kids');

    setState(() {
      kids = data;
    });
  }


  Future<void> exportAttendancePdf() async {
    final db = await DatabaseHelper.instance.database;

    // Get all kids
    final kids = await db.query('kids');

    // Generate Sundays
    final now = DateTime.now();
    final firstDay = DateTime(now.year - 1, 10, 1); // October last year
    final lastDay = DateTime(now.year, 8, 31);      // August this year

    List<DateTime> sundays = [];

    DateTime day = firstDay;

    while (day.weekday != DateTime.sunday) {
      day = day.add(const Duration(days: 1));
    }

    while (!day.isAfter(lastDay)) {
      sundays.add(day);
      day = day.add(const Duration(days: 7));
    }


    final pdf = pw.Document();


    final tableRows = <pw.TableRow>[];


    // Header row
    tableRows.add(
      pw.TableRow(
        children: [
          pw.Text("Photo"),
          pw.Text("Name"),
          pw.Text("Age"),

          ...sundays.map(
                (date) => pw.Text(
              "${date.day}/${date.month}",
            ),
          ),
        ],
      ),
    );


    // One row per kid
    for (final kid in kids) {

      pw.Widget photo = pw.Text("");

      final path = kid['photo']?.toString() ?? "";

      if (path.isNotEmpty &&
          File(path).existsSync()) {

        photo = pw.Container(
          width: 80,
          height: 80,
          alignment: pw.Alignment.center,
          child: pw.Image(
            pw.MemoryImage(
              File(path).readAsBytesSync(),
            ),
            width: 80,
            height: 80,
            fit: pw.BoxFit.cover,
          ),
        );
      }


      List<pw.Widget> cells = [

        photo,

        pw.Container(
          color: PdfColors.yellow,
          padding: const pw.EdgeInsets.all(5),
          child: pw.Text(
            kid['name'].toString(),
          ),
        ),

        pw.Text(
          kid['age'].toString(),
        ),
      ];


      // Attendance columns
      for (final sunday in sundays) {

        final date =
            "${sunday.year}-${sunday.month.toString().padLeft(2,'0')}-${sunday.day.toString().padLeft(2,'0')}";


        final result = await db.query(
          'attendance',
          where: 'kidId = ? AND date = ?',
          whereArgs: [
            kid['id'],
            date,
          ],
        );


        bool present = false;


        if (result.isNotEmpty) {
          present = result.first['present'] == 1;
        }


        cells.add(
          pw.Center(
            child: pw.Text(
              present ? "✓" : "",
            ),
          ),
        );
      }


      tableRows.add(
        pw.TableRow(
          children: cells,
        ),
      );
    }



    pdf.addPage(
      pw.MultiPage(
        margin: const pw.EdgeInsets.all(10), // small margins
        orientation: pw.PageOrientation.landscape,

        build: (context) => [

          pw.Text(
            "Club d'enfants - ........................ ans - culte : ............",
            style: pw.TextStyle(
              fontSize: 20,
            ),
          ),

          pw.SizedBox(height: 20),

          pw.Table(
            border: pw.TableBorder.all(),
            children: tableRows,
          ),
        ],
      ),
    );


    await Printing.sharePdf(
      bytes: await pdf.save(),
      filename: "attendance_sheet.pdf",
    );
  }



  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("Club d'enfants"),
      ),


      drawer: Drawer(

        child: ListView(

          children: [

            const DrawerHeader(

              decoration: BoxDecoration(
                color: Colors.blue,
              ),

              child: Text(
                "Club d'enfants",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                ),
              ),

            ),


            ListTile(

              leading: const Icon(
                Icons.picture_as_pdf,
              ),

              title: const Text(
                "Export Attendance PDF",
              ),


              onTap: () async {

                Navigator.pop(context);


                try {

                  await exportAttendancePdf();


                  if (!mounted) return;


                  ScaffoldMessenger.of(context)
                      .showSnackBar(
                    const SnackBar(
                      content:
                      Text("PDF created"),
                    ),
                  );


                } catch (e) {


                  if (!mounted) return;


                  ScaffoldMessenger.of(context)
                      .showSnackBar(
                    SnackBar(
                      content:
                      Text("PDF error: $e"),
                    ),
                  );

                }

              },

            ),

          ],

        ),

      ),



      body: kids.isEmpty

          ? const Center(
        child: Text(
          "No kids yet",
        ),
      )


          : ListView.builder(

        itemCount: kids.length,


        itemBuilder: (context,index){

          final kid = kids[index];


          return Card(

            child: ListTile(


              leading:

              kid['photo'] != null &&
                  kid['photo'] != ''

                  ?

              CircleAvatar(

                backgroundImage:

                FileImage(
                  File(
                    kid['photo'],
                  ),
                ),

              )

                  :

              const CircleAvatar(

                child:
                Icon(Icons.person),

              ),



              title: Text(
                kid['name'] ?? '',
              ),


              subtitle: Text(
                "Age: ${kid['age']}",
              ),



              onTap: () async {

                await Navigator.push(

                  context,

                  MaterialPageRoute(

                    builder: (_) =>
                        KidAttendancePage(
                          kid:kid,
                        ),

                  ),

                );

              },

            ),

          );

        },

      ),



      floatingActionButton:

      FloatingActionButton(

        child: const Icon(
          Icons.add,
        ),


        onPressed: () async {


          await Navigator.push(

            context,

            MaterialPageRoute(

              builder: (_) =>
              const AddKidPage(),

            ),

          );


          loadKids();

        },

      ),


    );

  }
}