import 'dart:io';

import 'package:demo_sql/data/local/db_helper.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class DbHelperTwo {

  DbHelperTwo._();

  static final DbHelperTwo getInstance=DbHelperTwo._();

  static final String TABLE_NOTES='notes';
  static final String COLUMN_NOTES_SNO='sno';
  static final String COLUMN_NOTES_TITLE='title';
  static final String COLUMN_NOTES_DESC='desc';

  Database? myDb;

  Future<Database>getDB()async{

    myDb??=await openDB();

    return myDb!;
  }

  Future<Database>openDB()async {

    Directory dire=await getApplicationDocumentsDirectory();
    String dirPath=join(dire.path,'dbNotes.db');

    return openDatabase(dirPath,onCreate: (db,version ){
      db.execute('create table $TABLE_NOTES($COLUMN_NOTES_SNO integer primary key autoincrement,$COLUMN_NOTES_TITLE text,$COLUMN_NOTES_DESC text)');
    },version: 1);

  }



}