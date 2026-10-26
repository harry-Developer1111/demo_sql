import 'dart:io';

import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class DbHelper {

  ///singletone
  DbHelper._();

  static final DbHelper getInstance=DbHelper._();

  //table note
  static final String TABLE_NOTE="note";
  static final String COLUMN_NOTE_SNO="s_no";
  static final String COLUMN_NOTE_TITLE="title";
  static final String COLUMN_NOTE_DESC="desc";

  Database? myDB;

    ///db open(path ->if exits then open else craete db)
    Future<Database> getDB()async{

      myDB ??= await openDB();
      return myDB!;

     /*
      if (myDB!=null){
        return myDB!;
      }else{
        myDB=await openDB();
        return myDB!;
      }
      */

    }

  Future<Database> openDB()async{

   Directory appDir=await getApplicationDocumentsDirectory();

   String dbPath=join(appDir.path,"noteDB.db");

   return await openDatabase(dbPath,onCreate: (db,version){
     //crete all your table heree
      db.execute("create table $TABLE_NOTE ( $COLUMN_NOTE_SNO integer primary key autoincrement,$COLUMN_NOTE_TITLE text, $COLUMN_NOTE_DESC text)");
      ///
     ///
     /// table name same na ho column same

   },version:1);

  }

    ///all queries
  ///insertion
  Future<bool> addNote({required String mTitle,required String mDesc})async{

      var db=await getDB();

      int rowsEffected=await db.insert(TABLE_NOTE, {
        COLUMN_NOTE_TITLE:mTitle,
        COLUMN_NOTE_DESC:mDesc
      });

      return rowsEffected>0;

   }

   //reading all data
   Future<List<Map<String,dynamic>>> getAllNotes()async{
     var db=await getDB();

     //select * from
     List<Map<String,dynamic>> mData=await db.query(TABLE_NOTE);

     return mData;
   }

   //upadte data
   Future<bool> updateData({required String mTitle,required String mDesc,required int sno})async{
      var db=await getDB();

      int rowEffected=await db.update(TABLE_NOTE,{
          COLUMN_NOTE_TITLE:mTitle,
          COLUMN_NOTE_DESC:mDesc
      },where: "$COLUMN_NOTE_SNO=$sno");

      return rowEffected>0;
   }

   //delete note
   Future<bool> deleteNote({required int sno})async{
     var db=await getDB();

     int rowEffected=await db.delete(TABLE_NOTE,where: "$COLUMN_NOTE_SNO = ?" , whereArgs: [ "$sno"]);

     return rowEffected>0;
   }


}