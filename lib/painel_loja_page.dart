import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:racaogo/cadastro_loja.dart';
import 'package:racaogo/login_page.dart';
import 'loja_page.dart';
import 'cadastro_produto.dart';

class PainelLoja extends StatelessWidget {
  final String uid;

  const PainelLoja({super.key, required this.uid});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.orange,
        title: const Text(
          "Painel da Loja",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),

        actions: [
          IconButton(
            icon: const Icon(Icons.logout),

            onPressed: () async {
              final confirmar = await showDialog<bool>(
                context: context,
                builder: (context) {
                  return AlertDialog(
                    title: const Text("Sair"),
                    content: const Text("Tem certeza que deseja sair?"),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text("Cancelar"),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text("Sair"),
                      ),
                    ],
                  );
                },
              );

              if (confirmar == true) {
                await FirebaseAuth.instance.signOut();

                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginPage()),
                  (route) => false,
                );
              }
            },
          ),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          children: [
            // CARD DO USUÁRIO
            Container(
              width: double.infinity,

              padding: const EdgeInsets.all(16),

              decoration: BoxDecoration(
                color: Colors.orange,
                borderRadius: BorderRadius.circular(20),
              ),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  const Text(
                    "Minha Loja",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    "ID: $uid",
                    style: const TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // MENU
            Expanded(
              child: ListView(
                children: [
                  menuCard(
                    icon: Icons.add,
                    title: "Cadastrar Produto",
                    subtitle: "Adicionar novos itens na loja",
                    color: Colors.green,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CadastroProduto(uid: uid),
                        ),
                      );
                    },
                  ),
                  menuCard(
                    icon: Icons.add,
                    title: "Cadastrar Loja",
                    subtitle: "Adicione sua loja",
                    color: Colors.green,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CadastroLoja(uid: uid),
                        ),
                      );
                    },
                  ),
                  menuCard(
                    icon: Icons.storefront,
                    title: "Ver Loja (Cliente)",
                    subtitle: "Visualizar como os clientes veem sua loja",
                    color: Colors.orange,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => LojaPage(
                            nome: '',
                            descricao: '',
                            endereco: '',
                            telefone: '',
                          ),
                        ),
                      );
                    },
                  ),
                  menuCard(
                    icon: Icons.inventory,
                    title: "Meus Produtos",
                    subtitle: "Ver e editar produtos",
                    color: Colors.blue,
                    onTap: () {},
                  ),

                  menuCard(
                    icon: Icons.shopping_cart,
                    title: "Vendas",
                    subtitle: "Pedidos dos clientes",
                    color: Colors.purple,
                    onTap: () {},
                  ),

                  menuCard(
                    icon: Icons.analytics,
                    title: "Relatórios",
                    subtitle: "Lucros e estatísticas",
                    color: Colors.red,
                    onTap: () {},
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget menuCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),

      child: InkWell(
        onTap: onTap,

        child: Container(
          padding: const EdgeInsets.all(16),

          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6)],
          ),

          child: Row(
            children: [
              CircleAvatar(
                radius: 25,
                backgroundColor: color,
                child: Icon(icon, color: Colors.white),
              ),

              const SizedBox(width: 15),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(subtitle, style: const TextStyle(color: Colors.grey)),
                  ],
                ),
              ),

              const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}
