import 'dart:math';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // 用于存储多行文本输入的内容
  final TextEditingController _multiLineController = TextEditingController();

  void _goRecitePage() {
    context.push('/recite', extra: _multiLineController.text);
  }

  // 自定义的默认多行文本列表
  final List<String> _defaultTexts = [
    '《春晓》・孟浩然\n春眠不觉晓，处处闻啼鸟\n夜来风雨声，花落知多少。',
    '《静夜思》・李白\n床前明月光，疑是地上霜。\n举头望明月，低头思故乡。',
    '《悯农二首・其二》・李绅\n锄禾日当午，汗滴禾下土。\n谁知盘中餐，粒粒皆辛苦。',
    '《望庐山瀑布》・李白\n日照香炉生紫烟，遥看瀑布挂前川。\n飞流直下三千尺，疑是银河落九天。',
    '《绝句》・杜甫\n两个黄鹂鸣翠柳，一行白鹭上青天。\n窗含西岭千秋雪，门泊东吴万里船。',
    '《登鹳雀楼》・王之涣\n白日依山尽，黄河入海流。\n欲穷千里目，更上一层楼。',
    '《游子吟》・孟郊\n慈母手中线，游子身上衣。\n临行密密缝，意恐迟迟归。\n谁言寸草心，报得三春晖。',
    '《枫桥夜泊》・张继\n月落乌啼霜满天，江枫渔火对愁眠。\n姑苏城外寒山寺，夜半钟声到客船。',
    '《水调歌头・明月几时有》・苏轼\n明月几时有？把酒问青天。\n人有悲欢离合，月有阴晴圆缺，此事古难全。\n但愿人长久，千里共婵娟。',
    '    盼望着，盼望着，东风来了，春天的脚步近了。\n\n    一切都像刚睡醒的样子，欣欣然张开了眼。山朗润起来了，水涨起来了，太阳的脸红起来了。\n\n    小草偷偷地从土里钻出来，嫩嫩的，绿绿的。园子里，田野里，瞧去，一大片一大片满是的。坐着，躺着，打两个滚，踢几脚球，赛几趟跑，捉几回迷藏。风轻悄悄的，草软绵绵的。\n\n    桃树、杏树、梨树，你不让我，我不让你，都开满了花赶趟儿。红的像火，粉的像霞，白的像雪。花里带着甜味儿；闭了眼，树上仿佛已经满是桃儿、杏儿、梨儿。花下成千成百的蜜蜂嗡嗡地闹着，大小的蝴蝶飞来飞去。野花遍地是：杂样儿，有名字的，没名字的，散在草丛里，像眼睛，像星星，还眨呀眨的。\n\n    “吹面不寒杨柳风”，不错的，像母亲的手抚摸着你。风里带来些新翻的泥土的气息，混着青草味儿，还有各种花的香，都在微微润湿的空气里酝酿。鸟儿将窠巢安在繁花嫩叶当中，高兴起来了，呼朋引伴地卖弄清脆的喉咙，唱出宛转的曲子，与轻风流水应和着。牛背上牧童的短笛，这时候也成天在嘹亮地响。\n    \n    雨是最寻常的，一下就是三两天。可别恼。看，像牛毛，像花针，像细丝，密密地斜织着，人家屋顶上全笼着一层薄烟。树叶子却绿得发亮，小草也青得逼你的眼。傍晚时候，上灯了，一点点黄晕的光，烘托出一片安静而和平的夜。乡下去，小路上，石桥边，有撑起伞慢慢走着的人；还有地里工作的农夫，披着蓑，戴着笠的。他们的草屋，稀稀疏疏的，在雨里静默着。\n\n    天上风筝渐渐多了，地上孩子也多了。城里乡下，家家户户，老老小小，他们也赶趟儿似的，一个个都出来了。舒活舒活筋骨，抖擞抖擞精神，各做各的一份事去。“一年之计在于春”，刚起头儿，有的是工夫，有的是希望。\n\n    春天像刚落地的娃娃，从头到脚都是新的，他生长着。\n\n    春天像小姑娘，花枝招展的，笑着，走着。\n\n    春天像健壮的青年，有铁一般的胳膊和腰脚，他领着我们上前去。\n',
  ];
  void _randomTarget() {
    final randomIndex = Random().nextInt(_defaultTexts.length);
    setState(() {
      _multiLineController.text = _defaultTexts[randomIndex];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text('HOME'),
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Padding(
          padding: EdgeInsetsGeometry.all(24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              spacing: 20,
              children: [
                Row(
                  spacing: 16,
                  children: [
                    Text(
                      '背诵神器',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    Spacer(),
                    ElevatedButton.icon(
                      icon: Icon(Icons.cleaning_services_rounded),
                      onPressed: (_multiLineController.text.isNotEmpty)
                          ? () {
                              _multiLineController.clear();
                              setState(() {});
                            }
                          : null,
                      label: Text('clean'),
                    ),
                    FilledButton.icon(
                      onPressed: (_multiLineController.text.isNotEmpty)
                          ? _goRecitePage
                          : null,
                      icon: Icon(Icons.generating_tokens_rounded),
                      label: Text('去背诵'),
                    ),
                  ],
                ),
                TextField(
                  controller: _multiLineController, // 绑定控制器
                  maxLines: null, // 允许无限多行
                  minLines: 8, // 最小显示3行
                  onChanged: (value) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: '输入要背诵的文稿',
                    hintText: '请输入多行内容...',
                    border: OutlineInputBorder(), // 带边框样式
                    alignLabelWithHint: true, // 标签与提示文本对齐
                  ),
                  keyboardType: TextInputType.multiline, // 弹出多行键盘
                ),
                // if (_multiLineController.text.isEmpty)
                Row(
                  spacing: 16,
                  children: [
                    Text('或者'),
                    OutlinedButton.icon(
                      icon: Icon(Icons.gesture_rounded),
                      onPressed: _randomTarget,
                      label: Text('随变来一个'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
