import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CadastroLoja extends StatefulWidget {
  final String uid;

  const CadastroLoja({super.key, required this.uid});

  @override
  State<CadastroLoja> createState() => _CadastroLojaState();
}

class _CadastroLojaState extends State<CadastroLoja> {
  final nome = TextEditingController();
  final endereco = TextEditingController();
  final telefone = TextEditingController();

  bool loading = false;

  Future salvarLoja() async {
    if (nome.text.isEmpty || endereco.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Preencha nome e endereço")));
      return;
    }

    setState(() => loading = true);

    try {
      await FirebaseFirestore.instance
          .collection('lojas')
          .doc(widget.uid) // 🔥 aqui muda tudo
          .set({
            'nome': nome.text,
            'endereco': endereco.text,
            'telefone': telefone.text,
            'ownerId': widget.uid,
            'createdAt': DateTime.now(),
          });
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Erro: $e")));
    }

    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),

      appBar: AppBar(
        backgroundColor: Colors.orange,
        title: const Text("Cadastrar Loja"),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // NOME LOJA
            TextField(controller: nome, decoration: input("Nome da Loja")),

            const SizedBox(height: 15),

            // ENDEREÇO
            TextField(controller: endereco, decoration: input("Endereço")),

            const SizedBox(height: 15),

            // TELEFONE
            TextField(
              controller: telefone,
              keyboardType: TextInputType.phone,
              decoration: input("Telefone (opcional)"),
            ),

            const SizedBox(height: 25),

            SizedBox(
              width: double.infinity,
              height: 55,

              child: ElevatedButton(
                onPressed: loading ? null : salvarLoja,

                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),

                child: loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        "SALVAR LOJA",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration input(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide.none,
      ),
    );
  }
}
