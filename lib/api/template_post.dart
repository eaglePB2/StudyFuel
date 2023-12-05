import 'dart:convert';
import 'package:http/http.dart' as http;

class CallApi{
  String url = "https://192.168.1.69:8000/api/studyfuel/"; //Insert API url here
  postData(data, apiUrl) async {
    var fullUrl = url + apiUrl;
    return await http.post(
      Uri.parse(fullUrl),
      body: jsonEncode(data),
      headers: setHeaders(),
    );
  }

  setHeaders()=>{
    'Content-type':'application/json',
    'Accept':'application/json',

  };
  
}

//execute code: 
/*
register() async {
  var data = {
    'name': nameController.text,
  };

  var res = await CallApi().postData(data, 'register');
  var body = json.decode(res.body);
  if(body['success']){
    Navigator.push(
      context, new MaterialPageRoute(builder: (context)=>Placeholder())
    );
  }
}
*/