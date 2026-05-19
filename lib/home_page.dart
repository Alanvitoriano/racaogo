import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:intl/intl.dart';
import 'package:racaogo/carrinho_page.dart';
import 'login_page.dart';
import 'loja_page.dart';

class CarrinhoItem {
  final String nome;
  final double preco;

  int quantidade;

  CarrinhoItem({
    required this.nome,
    required this.preco,
    required this.quantidade,
  });
}

List<CarrinhoItem> carrinho = [];

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String? lojaSelecionadaId;
  String search = "";
  String filtro = "menor_preco";

  double get totalCarrinho {
    double total = 0;
    for (var item in carrinho) {
      total += item.preco * item.quantidade;
    }
    return total;
  }

  void adicionarCarrinho(String nome, double preco, int qtd) {
    for (var item in carrinho) {
      if (item.nome == nome) {
        item.quantidade += qtd;
        setState(() {});
        return;
      }
    }

    carrinho.add(CarrinhoItem(nome: nome, preco: preco, quantidade: qtd));
    setState(() {});
  }

  final formatador = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');

  int get totalItensCarrinho {
    int total = 0;
    for (var item in carrinho) {
      total += item.quantidade;
    }
    return total;
  }

  String? lojaSelecionadaNome;
  String? lojaEndereco;
  String? lojaTelefone;
  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),

      appBar: AppBar(
        backgroundColor: Colors.orange,
        title: const Text('RacaoGo'),
        actions: [
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_cart),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CarrinhoPage(
                        carrinho: carrinho,
                        total: totalCarrinho,
                        enderecoLoja: lojaEndereco ?? "",
                        telefoneLoja: lojaTelefone ?? "",
                      ),
                    ),
                  );
                },
              ),
              if (carrinho.isNotEmpty)
                Positioned(
                  right: 6,
                  top: 6,
                  child: CircleAvatar(
                    radius: 9,
                    backgroundColor: Colors.red,
                    child: Text(
                      totalItensCarrinho.toString(),
                      style: const TextStyle(fontSize: 10, color: Colors.white),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),

      drawer: Drawer(
        child: ListView(
          children: [
            UserAccountsDrawerHeader(
              decoration: const BoxDecoration(color: Colors.orange),
              currentAccountPicture: CircleAvatar(
                backgroundImage: NetworkImage(
                  user?.photoURL ?? 'https://i.pravatar.cc/300',
                ),
              ),
              accountName: Text(user?.displayName ?? 'Usuário'),
              accountEmail: Text(user?.email ?? ''),
            ),

            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Sair'),
              onTap: () async {
                await FirebaseAuth.instance.signOut();
                await GoogleSignIn().signOut();

                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginPage()),
                  (route) => false,
                );
              },
            ),
          ],
        ),
      ),

      body: Column(
        children: [
          const SizedBox(height: 10),

          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Lojas Parceiras',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ),

          SizedBox(
            height: 120,
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('lojas')
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final lojas = snapshot.data!.docs;

                return ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: lojas.length,
                  itemBuilder: (context, index) {
                    final loja = lojas[index];

                    return lojaWidget(
                      context,
                      loja.id,
                      loja['nome'],
                      loja['endereco'],
                      loja['telefone'],
                    );
                  },
                );
              },
            ),
          ),

          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Produtos',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                // 🔎 SEARCH
                Expanded(
                  child: TextField(
                    onChanged: (value) {
                      setState(() {
                        search = value.toLowerCase();
                      });
                    },
                    decoration: InputDecoration(
                      hintText: "Pesquisar produto...",
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),

                // 🔽 ÍCONE DE FILTRO
                Container(
                  child: IconButton(
                    icon: const Icon(Icons.filter_list),
                    onPressed: () {
                      showModalBottomSheet(
                        context: context,
                        builder: (context) {
                          return SafeArea(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ListTile(
                                  leading: const Icon(Icons.arrow_downward),
                                  title: const Text("Menor preço"),
                                  onTap: () {
                                    setState(() {
                                      filtro = "menor_preco";
                                    });
                                    Navigator.pop(context);
                                  },
                                ),
                                ListTile(
                                  leading: const Icon(Icons.arrow_upward),
                                  title: const Text("Maior preço"),
                                  onTap: () {
                                    setState(() {
                                      filtro = "maior_preco";
                                    });
                                    Navigator.pop(context);
                                  },
                                ),
                                ListTile(
                                  leading: const Icon(Icons.sort_by_alpha),
                                  title: const Text("A → Z"),
                                  onTap: () {
                                    setState(() {
                                      filtro = "az";
                                    });
                                    Navigator.pop(context);
                                  },
                                ),
                                ListTile(
                                  leading: const Icon(
                                    Icons.sort_by_alpha_outlined,
                                  ),
                                  title: const Text("Z → A"),
                                  onTap: () {
                                    setState(() {
                                      filtro = "za";
                                    });
                                    Navigator.pop(context);
                                  },
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          if (lojaSelecionadaNome != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                margin: const EdgeInsets.only(top: 10),
                decoration: BoxDecoration(
                  color: Colors.orange.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  "Loja selecionada: $lojaSelecionadaNome",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ),
            ),
          if (lojaSelecionadaNome != null)
            TextButton(
              onPressed: () {
                setState(() {
                  lojaSelecionadaId = null;
                  lojaSelecionadaNome = null;
                });
              },
              child: const Text("Ver todas as lojas"),
            ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('produtos')
                  .orderBy('preco')
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                var produtos = snapshot.data!.docs.where((p) {
                  final marca = p['marca'].toString().toLowerCase();

                  final matchLoja = lojaSelecionadaId == null
                      ? true
                      : p['lojaId'] == lojaSelecionadaId;

                  final matchSearch = marca.contains(search);

                  return matchLoja && matchSearch;
                }).toList();

                // 🔽 APLICAR FILTRO (AQUI É O SEGREDO)
                if (filtro == "menor_preco") {
                  produtos.sort((a, b) => a['preco'].compareTo(b['preco']));
                }

                if (filtro == "maior_preco") {
                  produtos.sort((a, b) => b['preco'].compareTo(a['preco']));
                }

                if (filtro == "az") {
                  produtos.sort((a, b) => a['nome'].compareTo(b['nome']));
                }

                if (filtro == "za") {
                  produtos.sort((a, b) => b['nome'].compareTo(a['nome']));
                }

                return GridView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: produtos.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    childAspectRatio: 0.72,
                  ),
                  itemBuilder: (context, index) {
                    final p = produtos[index];

                    return produtoCard(
                      p['marca'] ?? '',
                      (p['preco'] ?? 0).toDouble(),
                      p['estoque'] ?? 0,
                      p['quantidadeUnidade'] ?? '',
                      p['tipo'] ?? '',
                      p['especie'] ?? '',
                      p['animalEspecifico'] ?? '',
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget lojaWidget(
    BuildContext context,
    String lojaId,
    String nome,
    String endereco,
    String telefone,
  ) {
    return GestureDetector(
      onTap: () {
        setState(() {
          lojaSelecionadaId = lojaId;
          lojaSelecionadaNome = nome;

          lojaEndereco = endereco;
          lojaTelefone = telefone;
        });
      },
      child: Container(
        width: 100,
        margin: const EdgeInsets.only(left: 16),
        child: Column(
          children: [
            const CircleAvatar(
              radius: 35,
              backgroundColor: Colors.orange,
              child: Icon(Icons.store),
            ),
            const SizedBox(height: 8),
            Text(nome),
          ],
        ),
      ),
    );
  }

  Widget produtoCard(
    String marca,
    double preco,
    int estoque,
    String unidade,
    String tipo,
    String especie,
    String animalEspecifico,
  ) {
    int qtd = 1;

    return StatefulBuilder(
      builder: (context, setState) {
        return Container(
          height: 270, // 👈 evita overflow
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min, // 👈 importante
            children: [
              const Icon(Icons.pets_outlined, size: 40, color: Colors.orange),

              Text(
                "$tipo: $marca $unidade",
                style: const TextStyle(fontSize: 14),
              ),
              Text(formatador.format(preco)),
              Text(especie),
              if (animalEspecifico.isNotEmpty) Text(animalEspecifico),

              Text(
                "$estoque"
                " unid",
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    onPressed: qtd > 1 ? () => setState(() => qtd--) : null,
                    icon: const Icon(Icons.remove),
                  ),
                  Text(qtd.toString()),
                  IconButton(
                    onPressed: qtd < estoque
                        ? () => setState(() => qtd++)
                        : null,
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    adicionarCarrinho(marca, preco, qtd);
                  },
                  icon: const Icon(Icons.shopping_cart),
                  label: const Text("Comprar"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
