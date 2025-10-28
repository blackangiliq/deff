import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Diffie-Hellman Calculator',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const DiffieHellmanPage(),
    );
  }
}

class DiffieHellmanPage extends StatefulWidget {
  const DiffieHellmanPage({super.key});

  @override
  State<DiffieHellmanPage> createState() => _DiffieHellmanPageState();
}

class _DiffieHellmanPageState extends State<DiffieHellmanPage> {
  final TextEditingController _qController = TextEditingController(text: '11');
  final TextEditingController _alphaController = TextEditingController(
    text: '2',
  );
  final TextEditingController _aliceSecretController = TextEditingController(
    text: '5',
  );
  final TextEditingController _bobSecretController = TextEditingController(
    text: '7',
  );

  List<List<int>>? _powerTable;
  List<int>? _primitiveRoots;
  int? _alicePublic;
  int? _bobPublic;
  int? _aliceSharedKey;
  int? _bobSharedKey;
  List<int>? _alphaPowers;
  bool _calculated = false;

  // حساب a^b mod m
  int modPow(int base, int exponent, int modulus) {
    if (modulus == 1) return 0;
    int result = 1;
    base = base % modulus;
    while (exponent > 0) {
      if (exponent % 2 == 1) {
        result = (result * base) % modulus;
      }
      exponent = exponent >> 1;
      base = (base * base) % modulus;
    }
    return result;
  }

  // التحقق من كون alpha جذر بدائي
  bool isPrimitiveRoot(int alpha, int q) {
    Set<int> powers = {};
    for (int i = 1; i < q; i++) {
      powers.add(modPow(alpha, i, q));
    }
    return powers.length == q - 1;
  }

  // حساب جدول القوى لكل alpha
  void calculatePowerTable(int q) {
    _powerTable = [];
    _primitiveRoots = [];

    for (int alpha = 1; alpha < q; alpha++) {
      List<int> row = [];
      for (int power = 1; power <= q - 1; power++) {
        int value = modPow(alpha, power, q);
        row.add(value);
      }
      _powerTable!.add(row);

      // إذا كان هذا جذر بدائي، أضفه للقائمة
      if (isPrimitiveRoot(alpha, q)) {
        _primitiveRoots!.add(alpha);
      }
    }
  }

  void calculate() {
    int q = int.tryParse(_qController.text) ?? 11;
    int alpha = int.tryParse(_alphaController.text) ?? 2;
    int aliceSecret = int.tryParse(_aliceSecretController.text) ?? 5;
    int bobSecret = int.tryParse(_bobSecretController.text) ?? 7;

    // حساب جدول القوى
    calculatePowerTable(q);

    // حساب قوى alpha المختارة
    _alphaPowers = [];
    for (int lambda = 1; lambda <= q - 1; lambda++) {
      _alphaPowers!.add(modPow(alpha, lambda, q));
    }

    // حساب المفاتيح العامة
    _alicePublic = modPow(alpha, aliceSecret, q);
    _bobPublic = modPow(alpha, bobSecret, q);

    // حساب المفاتيح المشتركة
    _aliceSharedKey = modPow(_bobPublic!, aliceSecret, q);
    _bobSharedKey = modPow(_alicePublic!, bobSecret, q);

    setState(() {
      _calculated = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Diffie-Hellman Key Exchange'),
        centerTitle: true,
        elevation: 2,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'المعطيات (Input Parameters)',
                      style: Theme.of(
                        context,
                      ).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.blue.shade700,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _qController,
                            decoration: const InputDecoration(
                              labelText: 'Prime Modulus (q)',
                              border: OutlineInputBorder(),
                              prefixText: 'q = ',
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: TextField(
                            controller: _alphaController,
                            decoration: const InputDecoration(
                              labelText: 'Primitive Root (α)',
                              border: OutlineInputBorder(),
                              prefixText: 'α = ',
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _aliceSecretController,
                            decoration: InputDecoration(
                              labelText: 'Alice Secret Key',
                              border: const OutlineInputBorder(),
                              prefixText: 'Xa = ',
                              fillColor: Colors.pink.shade50,
                              filled: true,
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: TextField(
                            controller: _bobSecretController,
                            decoration: InputDecoration(
                              labelText: 'Bob Secret Key',
                              border: const OutlineInputBorder(),
                              prefixText: 'Xb = ',
                              fillColor: Colors.blue.shade50,
                              filled: true,
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: calculate,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'احسب (Calculate)',
                        style: TextStyle(fontSize: 18),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (_calculated) ...[
              const SizedBox(height: 20),
              _buildTableExplanationCard(),
              const SizedBox(height: 20),
              _buildPowerTableCard(),
              const SizedBox(height: 20),
              _buildKeyExchangeVisualization(),
              const SizedBox(height: 20),
              _buildSolutionStepsCard(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTableExplanationCard() {
    int q = int.tryParse(_qController.text) ?? 11;

    return Card(
      elevation: 4,
      color: Colors.amber.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.lightbulb, color: Colors.amber.shade700, size: 32),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'لماذا نستخدم الجدول؟ (Why use the table?)',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.amber.shade900,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 12),
            _buildExplanationPoint(
              '1',
              'إيجاد الجذور البدائية (Primitive Roots)',
              'الجدول يساعدنا في تحديد أي قيم α هي جذور بدائية للعدد q. الجذر البدائي يولد جميع الأعداد من 1 إلى q-1.',
              Colors.purple,
            ),
            const SizedBox(height: 8),
            _buildExplanationPoint(
              '2',
              'التحقق من الدورة الكاملة (Full Cycle)',
              'إذا كانت قوى α تنتج جميع القيم من 1 إلى q-1 دون تكرار، فهو جذر بدائي مناسب للاستخدام في Diffie-Hellman.',
              Colors.blue,
            ),
            const SizedBox(height: 8),
            _buildExplanationPoint(
              '3',
              'الأمان (Security)',
              'الجذور البدائية تجعل من الصعب حساب المفتاح السري من المفتاح العام (مشكلة اللوغاريتم المنفصل).',
              Colors.red,
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green.shade100,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.green.shade400, width: 2),
              ),
              child: Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.green.shade700),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'الجذور البدائية لـ q=$q هي: ${_primitiveRoots!.join(", ")}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.green.shade900,
                      ),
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

  Widget _buildExplanationPoint(
    String number,
    String title,
    String description,
    Color color,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          child: Center(
            child: Text(
              number,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey.shade700,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPowerTableCard() {
    int q = int.tryParse(_qController.text) ?? 11;

    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'جدول القوى (Powers of α over Z$q)',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.green.shade700,
              ),
            ),
            const SizedBox(height: 16),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: _buildPowerTable(q),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPowerTable(int q) {
    return Table(
      border: TableBorder.all(color: Colors.grey.shade400, width: 1),
      defaultColumnWidth: const IntrinsicColumnWidth(),
      children: [
        // Header row
        TableRow(
          decoration: BoxDecoration(color: Colors.blue.shade100),
          children: [
            _buildTableCell('α', isHeader: true),
            for (int i = 2; i <= q - 1; i++)
              _buildTableCell('α$i', isHeader: true),
          ],
        ),
        // Data rows
        for (int rowIndex = 0; rowIndex < _powerTable!.length; rowIndex++)
          TableRow(
            decoration: BoxDecoration(
              color:
                  _primitiveRoots!.contains(rowIndex + 1)
                      ? Colors.green.shade50
                      : (rowIndex % 2 == 0
                          ? Colors.white
                          : Colors.grey.shade50),
            ),
            children: [
              for (int value in _powerTable![rowIndex])
                _buildTableCell('$value'),
            ],
          ),
      ],
    );
  }

  Widget _buildTableCell(String text, {bool isHeader = false}) {
    return Container(
      padding: const EdgeInsets.all(12),
      child: Center(
        child: Text(
          text,
          style: TextStyle(
            fontWeight: isHeader ? FontWeight.bold : FontWeight.normal,
            fontSize: isHeader ? 14 : 13,
            color: isHeader ? Colors.blue.shade900 : Colors.black87,
          ),
        ),
      ),
    );
  }

  Widget _buildKeyExchangeVisualization() {
    int q = int.tryParse(_qController.text) ?? 11;
    int alpha = int.tryParse(_alphaController.text) ?? 2;
    int aliceSecret = int.tryParse(_aliceSecretController.text) ?? 5;
    int bobSecret = int.tryParse(_bobSecretController.text) ?? 7;

    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(
              'التبادل المرئي (Key Exchange Visualization)',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple.shade700,
              ),
            ),
            const SizedBox(height: 24),

            // Public parameters
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade400, width: 2),
              ),
              child: Column(
                children: [
                  const Text(
                    '🌐 معلومات عامة (Public)',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  Text('q = $q (Prime Modulus)'),
                  Text('α = $alpha (Primitive Root)'),
                ],
              ),
            ),
            const SizedBox(height: 24),

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Alice
                Expanded(
                  child: _buildUserCard(
                    'Alice',
                    Colors.pink,
                    aliceSecret,
                    _alicePublic!,
                    'Xa',
                    'Ya',
                  ),
                ),

                const SizedBox(width: 16),

                // Exchange arrows
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 60),
                    _buildArrow('Ya = $_alicePublic', Colors.pink, true),
                    const SizedBox(height: 8),
                    _buildArrow('Yb = $_bobPublic', Colors.blue, false),
                  ],
                ),

                const SizedBox(width: 16),

                // Bob
                Expanded(
                  child: _buildUserCard(
                    'Bob',
                    Colors.blue,
                    bobSecret,
                    _bobPublic!,
                    'Xb',
                    'Yb',
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Shared key
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.green.shade100, Colors.green.shade200],
                ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.green.shade700, width: 3),
                boxShadow: [
                  BoxShadow(
                    color: Colors.green.shade200,
                    blurRadius: 8,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Column(
                children: [
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.lock, color: Colors.green, size: 32),
                      SizedBox(width: 12),
                      Text(
                        'المفتاح المشترك (Shared Secret)',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'K = $_aliceSharedKey',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.green.shade900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    '✓ Alice و Bob يمتلكان الآن نفس المفتاح السري!',
                    style: TextStyle(fontSize: 14, fontStyle: FontStyle.italic),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserCard(
    String name,
    Color color,
    int secret,
    int publicKey,
    String secretVar,
    String publicVar,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color, width: 3),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: color,
            child: Text(
              name[0],
              style: const TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            name,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color.withOpacity(0.9),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.red.shade100,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.red, width: 2),
            ),
            child: Column(
              children: [
                const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.visibility_off, size: 16, color: Colors.red),
                    SizedBox(width: 4),
                    Text(
                      'سري (Private)',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '$secretVar = $secret',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.green.shade100,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.green, width: 2),
            ),
            child: Column(
              children: [
                const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.visibility, size: 16, color: Colors.green),
                    SizedBox(width: 4),
                    Text(
                      'عام (Public)',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '$publicVar = $publicKey',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildArrow(String text, Color color, bool toRight) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color, width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children:
            toRight
                ? [
                  Text(
                    text,
                    style: TextStyle(fontWeight: FontWeight.bold, color: color),
                  ),
                  const SizedBox(width: 8),
                  Icon(Icons.arrow_forward, color: color, size: 24),
                ]
                : [
                  Icon(Icons.arrow_back, color: color, size: 24),
                  const SizedBox(width: 8),
                  Text(
                    text,
                    style: TextStyle(fontWeight: FontWeight.bold, color: color),
                  ),
                ],
      ),
    );
  }

  Widget _buildSolutionStepsCard() {
    int q = int.tryParse(_qController.text) ?? 11;
    int alpha = int.tryParse(_alphaController.text) ?? 2;
    int aliceSecret = int.tryParse(_aliceSecretController.text) ?? 5;
    int bobSecret = int.tryParse(_bobSecretController.text) ?? 7;

    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'خطوات الحل التفصيلية (Detailed Solution Steps)',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.orange.shade700,
              ),
            ),
            const SizedBox(height: 16),

            // عرض قوى alpha
            _buildStepCard(
              'Step 1: حساب قوى α (Compute α^λ mod q)',
              '''
${alpha}^λ (1 ≤ λ ≤ ${q - 1}):
${List.generate(q - 1, (i) => '${alpha}^${i + 1}').join('  ')}

${alpha}^λ (mod $q):
${_alphaPowers!.join('   ')}
''',
              Colors.blue.shade50,
              Icons.calculate,
              Colors.blue,
            ),

            const SizedBox(height: 12),

            // Alice calculations
            _buildStepCard(
              'Step 2: حسابات Alice',
              '''
Alice تختار مفتاح سري: Xa = $aliceSecret (يبقى سري 🔒)

Alice تحسب المفتاح العام:
Ya ≡ α^Xa (mod q)
   ≡ $alpha^$aliceSecret (mod $q)
   ≡ $_alicePublic

Alice ترسل Ya = $_alicePublic إلى Bob (عام 🌐)
''',
              Colors.pink.shade50,
              Icons.person,
              Colors.pink,
            ),

            const SizedBox(height: 12),

            // Bob calculations
            _buildStepCard(
              'Step 3: حسابات Bob',
              '''
Bob يختار مفتاح سري: Xb = $bobSecret (يبقى سري 🔒)

Bob يحسب المفتاح العام:
Yb ≡ α^Xb (mod q)
   ≡ $alpha^$bobSecret (mod $q)
   ≡ $_bobPublic

Bob يرسل Yb = $_bobPublic إلى Alice (عام 🌐)
''',
              Colors.blue.shade50,
              Icons.person_outline,
              Colors.blue,
            ),

            const SizedBox(height: 12),

            // Shared key calculation
            _buildStepCard(
              'Step 4: حساب المفتاح المشترك',
              '''
Alice تحسب (باستخدام Yb من Bob و Xa الخاص بها):
K = Yb^Xa (mod q)
  = $_bobPublic^$aliceSecret (mod $q)
  = $_aliceSharedKey

Bob يحسب (باستخدام Ya من Alice و Xb الخاص به):
K = Ya^Xb (mod q)
  = $_alicePublic^$bobSecret (mod $q)
  = $_bobSharedKey

✓ المفتاح المشترك = $_aliceSharedKey
''',
              Colors.green.shade50,
              Icons.lock,
              Colors.green,
            ),

            const SizedBox(height: 16),

            // Security note
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.orange.shade700, width: 2),
              ),
              child: Row(
                children: [
                  Icon(Icons.security, color: Colors.orange.shade700, size: 32),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '🔐 ملاحظة أمنية',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Colors.orange.shade900,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'المفاتيح السرية (Xa, Xb) لم ترسل أبداً عبر القناة! فقط المفاتيح العامة (Ya, Yb) تم تبادلها. المهاجم لا يستطيع حساب المفتاح المشترك من المعلومات العامة فقط.',
                          style: TextStyle(fontSize: 13, height: 1.4),
                        ),
                      ],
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

  Widget _buildStepCard(
    String title,
    String content,
    Color bgColor,
    IconData icon,
    Color iconColor,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: iconColor, size: 24),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: const TextStyle(
              fontSize: 14,
              fontFamily: 'monospace',
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _qController.dispose();
    _alphaController.dispose();
    _aliceSecretController.dispose();
    _bobSecretController.dispose();
    super.dispose();
  }
}
