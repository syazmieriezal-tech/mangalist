import 'package:flutter/material.dart';

void main() => runApp(MyApp());

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Manga App',
      theme: ThemeData(primarySwatch: Colors.red),
      home: HomePage(),
    );
  }
}

// MODEL
class Manga {
  final String title;
  final String image;
  final double rating;
  final int price;
  final String description;

  Manga(this.title, this.image, this.rating, this.price, this.description);
}

// HOME
class HomePage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Manga> mangaList = [
    Manga("Jujutsu Kaisen", "download.png", 4.5, 10, "Popular dark fantasy."),
    Manga("Spider-Verse", "download2.png", 5.0, 10, "Multiverse hero story."),
    Manga("Demon Slayer", "demon.png", 4.2, 15, "Demon hunting story."),
    Manga("One Piece", "onepiece.png", 4.8, 12, "Pirate adventure."),
    Manga("Attack on Titan", "aot.png", 4.6, 13, "Titan war story."),
    Manga("Naruto", "naruto.png", 4.7, 11, "Ninja journey."),
  ];

  String search = "";
  String sort = "none";
  Set<String> favorites = {};

  @override
  Widget build(BuildContext context) {
    var filtered = mangaList
        .where((m) => m.title.toLowerCase().contains(search.toLowerCase()))
        .toList();

    if (sort == "rating") {
      filtered.sort((a, b) => b.rating.compareTo(a.rating));
    } else if (sort == "price") {
      filtered.sort((a, b) => a.price.compareTo(b.price));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text("Mangalist"),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // SEARCH + SORT
          Padding(
            padding: EdgeInsets.all(10),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: "Search manga...",
                      prefixIcon: Icon(Icons.search),
                      filled: true,
                      fillColor: Colors.grey[200],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onChanged: (value) {
                      setState(() => search = value);
                    },
                  ),
                ),
                SizedBox(width: 8),
                PopupMenuButton<String>(
                  onSelected: (value) {
                    setState(() => sort = value);
                  },
                  icon: Icon(Icons.sort),
                  itemBuilder: (context) => [
                    PopupMenuItem(value: "none", child: Text("Default")),
                    PopupMenuItem(value: "rating", child: Text("Rating")),
                    PopupMenuItem(value: "price", child: Text("Price")),
                  ],
                )
              ],
            ),
          ),

          // GRID
          Expanded(
            child: GridView.builder(
              padding: EdgeInsets.all(10),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.68,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: filtered.length,
              itemBuilder: (context, index) {
                return MangaCard(
                  manga: filtered[index],
                  isFav: favorites.contains(filtered[index].title),
                  onFavToggle: () {
                    setState(() {
                      if (favorites.contains(filtered[index].title)) {
                        favorites.remove(filtered[index].title);
                      } else {
                        favorites.add(filtered[index].title);
                      }
                    });
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// CARD
class MangaCard extends StatelessWidget {
  final Manga manga;
  final bool isFav;
  final VoidCallback onFavToggle;

  MangaCard({
    required this.manga,
    required this.isFav,
    required this.onFavToggle,
  });

  List<Widget> buildStars(double rating) {
    return List.generate(5, (i) {
      if (i < rating.floor()) {
        return Icon(Icons.star, color: Colors.amber, size: 14);
      } else if (i < rating) {
        return Icon(Icons.star_half, color: Colors.amber, size: 14);
      } else {
        return Icon(Icons.star_border, color: Colors.amber, size: 14);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      elevation: 6,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => DetailPage(manga: manga),
            ),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // IMAGE
            Stack(
              children: [
                Hero(
                  tag: manga.title,
                  child: ClipRRect(
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(20)),
                    child: Image.asset(
                      "assets/images/" + manga.image,
                      height: 140,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),

                // FAVORITE BUTTON
                Positioned(
                  right: 8,
                  top: 8,
                  child: GestureDetector(
                    onTap: onFavToggle,
                    child: CircleAvatar(
                      backgroundColor: Colors.white,
                      child: Icon(
                        isFav ? Icons.favorite : Icons.favorite_border,
                        color: Colors.red,
                      ),
                    ),
                  ),
                )
              ],
            ),

            Padding(
              padding: EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    manga.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),

                  SizedBox(height: 4),

                  Row(
                    children: [
                      ...buildStars(manga.rating),
                      SizedBox(width: 5),
                      Text(manga.rating.toString(),
                          style: TextStyle(fontSize: 11)),
                    ],
                  ),

                  SizedBox(height: 4),

                  Text(
                    "RM ${manga.price}",
                    style: TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// DETAIL PAGE
class DetailPage extends StatelessWidget {
  final Manga manga;

  DetailPage({required this.manga});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(manga.title)),
      body: ListView(
        children: [
          Hero(
            tag: manga.title,
            child: Image.asset(
              "assets/images/" + manga.image,
              height: 250,
              fit: BoxFit.cover,
            ),
          ),
          Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  manga.title,
                  style:
                      TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 10),
                Text(manga.description),
                SizedBox(height: 10),
                Text(
                  "RM ${manga.price}",
                  style: TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}