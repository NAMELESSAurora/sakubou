import base64,subprocess,os,re
import os; D=os.path.dirname(os.path.abspath(__file__))+'/../../'; T=D+'第七稿样张/'; TMP=os.environ.get('TMPDIR','/tmp')+'/plan7/'
fs=sorted(f for f in os.listdir(T) if f.endswith('.jpg'))
def img(n,cap,cls=''):
    f=[x for x in fs if x.startswith('%02d_'%n)][0]; o=TMP+'e%02d.jpg'%n
    subprocess.run(['sips','-Z','1280','-s','formatOptions','62',T+f,'--out',o],capture_output=True)
    b=base64.b64encode(open(o,'rb').read()).decode()
    return f'<figure class="{cls}"><img src="data:image/jpeg;base64,{b}" alt="{cap}" loading="lazy"><figcaption>{cap}</figcaption></figure>'
def pic(p,cap,w=1500):
    o=TMP+'p%d.jpg'%(abs(hash(p))%99999); subprocess.run(['sips','-Z',str(w),'-s','formatOptions','64',p,'--out',o],capture_output=True)
    return f'<figure><img src="data:image/jpeg;base64,{base64.b64encode(open(o,"rb").read()).decode()}" alt="{cap}" loading="lazy"><figcaption>{cap}</figcaption></figure>'
def two(*a): return '<div class="two">'+''.join(a)+'</div>'
def tab(h,rows,cls=''): return f'<div class="tw"><table class="{cls}"><thead><tr>'+''.join(f'<th>{x}</th>' for x in h)+'</tr></thead><tbody>'+''.join('<tr>'+''.join(f'<td>{x}</td>' for x in r)+'</tr>' for r in rows)+'</tbody></table></div>'
css='''
:root{--bg:#0c1226;--pa:#141c36;--tx:#e6eaf4;--mu:#9aa6c4;--ln:#2a3558;--ac:#4fd8b4;--rd:#f0604a}
*{box-sizing:border-box}body{margin:0;background:var(--bg);color:var(--tx);font:16px/1.8 -apple-system,"PingFang SC","Noto Sans SC",sans-serif;-webkit-text-size-adjust:100%}
main{max-width:1040px;margin:0 auto;padding:0 20px 96px}.t{max-width:720px}
header{padding:56px 0 28px}h1{font-size:34px;line-height:1.3;margin:0 0 12px;font-weight:650;text-wrap:balance}header p{color:var(--mu);margin:0;max-width:640px}
h2{font-size:24px;line-height:1.4;margin:72px 0 14px;font-weight:650;text-wrap:balance}h3{font-size:18px;margin:36px 0 8px;font-weight:650}
p{margin:0 0 14px}ul,ol{margin:0 0 16px;padding-left:1.3em}li{margin:5px 0}b{font-weight:650;color:#fff}
figure{margin:24px 0}img{display:block;width:100%;height:auto;border-radius:4px}figcaption{color:var(--mu);font-size:14px;line-height:1.6;margin-top:8px}
.two{display:grid;grid-template-columns:1fr 1fr;gap:16px;margin:24px 0}.two figure{margin:0}
.tw{overflow-x:auto;margin:18px 0 24px}table{border-collapse:collapse;width:100%;font-size:15px;line-height:1.65}th{text-align:left;color:var(--mu);font-weight:500;font-size:14px;padding:8px 14px 8px 0;border-bottom:1px solid var(--ln);white-space:nowrap}td{padding:12px 14px 12px 0;border-bottom:1px solid var(--ln);vertical-align:top}
td:first-child{font-variant-numeric:tabular-nums}.shots td:first-child{white-space:nowrap;color:var(--ac)}.shots td:nth-child(2){min-width:240px}.shots td:nth-child(3){min-width:240px}
a{color:var(--ac)}.ask{background:var(--pa);padding:18px 20px;border-radius:6px;margin:20px 0}.ask p:last-child{margin:0}
@media(max-width:720px){.shots thead{display:none}.shots tr{display:block;padding:14px 0;border-bottom:1px solid var(--ln)}.shots td{display:block;border:0;padding:0 0 6px}.shots td:nth-child(3){color:var(--mu)}.shots td:nth-child(3)::before{content:"接下一镜：";color:var(--ac)}.two{grid-template-columns:1fr}h1{font-size:27px}h2{font-size:21px;margin-top:56px}header{padding-top:36px}}
'''
b=[]
a=b.append
a('''<header><h1>《朔望》导演方案 · 第七稿</h1><p>2026-12-23。按你对第五版前段的意见重写 0:00–1:26，之后的段落先定方向。文中的图都是这几天新搭的粗样，直接从渲染器里出的，没有后期修图。</p></header>''')
a(img(1,'从巨鸟居的门洞往回看：绘卷上的月读已经是一座大都会，在巨人的庭园里只有门槛那么高。'))
a('<div class="t"><h2>这一稿的核心</h2><p>用了你的点子：<b>绘卷里的月读是一座大城，绘卷外面还有更大的东西。</b>金阁、月宫、鸟居、松和船立在海里，绘卷漂在它们中间，像摊在庭园水池上的一幅画。</p><p>全片因此只有一个动作：我们从月亮上跳下来，<b>一级一级地变小</b>，变成流星，变成一道光，变成笋，变成走进城里的一个人。最后拉远，才看见这座城原来有多小。</p></div>')
a('<div class="t"><h2>你的意见，对应怎么改</h2></div>')
a(tab(['你说的','这一稿'],[
 ['后空翻突兀','删掉。蹬地以后眼睛一直盯着地球，地球从头顶一直放大到充满画面，中间不转身。脚下的坑在蹬地那一下用广角带到。'],
 ['运镜断联','查出 7 处断点，逐处给了接法，见后面的分镜表。规矩是：上一镜往哪边走、多快、盯着什么，下一镜就接着走。不再用黑场和白场过渡。'],
 ['绘卷局促、过时','绘卷不再是全部的世界。它外面多了一圈巨构，海也成了有浪的大海。'],
 ['舞台不够还原','两座舞台重做。三人 live 是一只架在城上空的朱漆大盃，顶屏照原作；初见 live 的鱼骨、水母、星河全部换成小字粒子。'],
 ['旧案的金阁、神狐、月兔','都用上了，放在绘卷外面做巨构。神狐和月兔是小字粒子全息，建筑仍是实体体素。'],
 ['RGB 电线杆','做成“电线杆竹”：水泥杆的箍是竹节，杆身的缝里流着彩光，横担和瓷瓶上长竹枝，门是一扇椭圆的金襖。'],
 ['登录鸟居、破土、流星','连成一条线，见下一节。'],
 ['大海要有波涛，巨构要碰到水','浪会拍在鸟居和石基上，起沫，溅成雾。'],
 ['水滴变成雨、天气和彩虹','做成一条天气线，见“天气”一节。'],
 ['立绘做大全息','三位主角各四套服饰和动作，用你喜欢的画师串画的，拆层后做成有前后视差的粒子全息，立在城里和海上。见“大全息”一节。'],
 ['配角做剪影','路人和观众全是剪影，只有伞、灯笼和手灯是亮的。三位主角才有脸和颜色。']]))
a('<div class="t"><h2>开场这条线：流星、竹、鸟居</h2><p>我去看了官方预告。原作里这三样本来就是连着的：流星从蓝夜里砸下来，<b>砸中的正是电线杆</b>，电线随即流起彩光；登录时，浑身纯白的人站在满是灯笼的静水上，<b>伸手按进鸟居中间那道青色的水幕</b>，样貌才变出来。所以开场可以照这个顺序，一口气走完：</p></div>')
a(two(img(15,'一、我们就是那颗流星。月面上的一跃，到这里成了一条绞在一起的彩色光尾。'),img(16,'二、砸中。光绕着杆子流到地上，同时沿电线推出去。')))
a(img(17,'三、光跑到哪根，哪根才亮。整片电线杆竹林一根接一根醒过来。'))
a('<div class="t"><p>雷击按“丝滑、流畅、精致”重做过：没有硬折线，全部是连续的光丝，尾巴细下去、慢慢散。动态在 <b>动态_流星砸中电线杆竹_1080p60.mp4</b>，逐帧量过，没有跳帧。</p></div>')
a(two(img(22,'四、光从杆根钻进土里。这里接你认可的土中跟拍，机位不动；笋尖的光从黄绿改成流动的彩光。（第五版原镜）'),img(14,'五、笋长成新的电线杆竹。裂缝在金襖上走到底，两只竹把手往两边一让，门开了。')))
a(img(18,'六、门后不是城，是登录的地方：静水、灯笼、满月和一座鸟居。八千代的坐骑萨卡班甲鱼在门边候着，它是一张有厚度的立绘全息，由细小的光粒组成，不用字符。'))
a(two(img(19,'七、伸手按上去，水幕推开一圈圈波纹。穿过去的那一刻正好是 0:58 的重音，城在眼前折起来。'),img(13,'电线杆竹林平时的样子。')))
a('<div class="t"><h2>大小：人、城、巨人</h2><p>三级大小一定要在同一个画面里出现，才有巨构感。中轴是大鸟居框着月亮；左边是月宫和月兔，右边是金阁和神狐；近处有松岛和一艘船。打光照京都的夜间特别拜观来：四周是暗的，只有要看的东西从脚下被照亮。</p></div>')
a(img(2,'最远的一级：绘卷摊在海上。它外面每一样东西都比它高。'))
a(img(3,'贴着海面进门。城的上空架着三人舞台那只大盃。'))
a('<div class="t"><h2>天气：浪、雨、月虹</h2><p>你说的“波涛的水滴作为月读的雨”，我把它做成一条因果线，全片的天气都从这里来：</p><ol><li>大浪拍在巨鸟居脚下，水珠溅得很高。</li><li>镜头跟住其中最大的一颗。水珠里，整座城是倒着的。</li><li>它落进绘卷，对城里的人来说，这就是一场雨。</li><li>雨停，背着月亮的那半边天升起一道月虹。</li></ol><p>这颗水珠也用来换大小：跟着它，镜头不用切，就从巨人的海掉进了人的街。</p></div>')
a(img(4,'水珠里倒着的城。'))
a(two(img(5,'雨落进街里。路人都是剪影。'),img(6,'雨停以后，月虹跨过整条街。')))
a('<div class="t"><h2>两座舞台</h2><h3>三人 live：架在城上空的朱漆大盃</h3><p>月见酒的大盃，里面坐着八层观众，盃底是方舞台。它自己就是城里最大的一件东西。</p></div>')
a(img(7,'大盃在城里的样子。'))
a('<div class="t"><p><b>顶屏查过了。</b>原作是一圈互不相连的 16:9 黑屏，屏与屏之间空着大约三成屏宽，正面没有亮框，青白的光在背面；彩方块串挂在屏幕内侧。<b>原作没有穿模，穿模的是我们上一版</b>：屏角碰着屏角，方块串和红线从屏幕里穿过去。</p><p>现在照原作重做，并逐件量了离屏幕最近的距离：斜拉红线 1.40 米，方块串 2.46 米，相邻两块屏 2.65 米，外圈钢索 5.0 米，立柱 5.6 米，圆灯 5.68 米。没有东西碰到屏幕。</p></div>')
a(img(8,'从观众席看。前排是剪影和手灯，场里落着字雨。'))
a(two(img(9,'十二块顶屏，互不相连，平时是黑的。'),img(10,'从盃沿往里看。'))) 
a('<div class="t"><h3>初见 live：小字粒子的海</h3><p>极光海面、朱红鸟居，全息鱼骨、水母和旋成星河的鱼群。每一粒都是一个实体的发光小字。</p></div>')
a(two(img(11,'全息鱼骨、水母和字的星河。'),img(12,'字鱼从头顶绕过去。')))
a('<div class="t"><h2>大全息：三位主角立在城里</h2><p>城里有几处巨大的人像全息。每一张都按前后拆成三到五层：头发、身体、脸、伞、键盘、尾巴各在自己的深度上，每层又有一点鼓起。镜头一动，层与层就错开，看着像一件立体的光雕，而不是一块广告牌。它们全部由细小的光粒组成，不用字符，和神狐、月兔的字符全息分得开。</p><p>拆层用的是 Flow 的 Image Extract，被挡住的部分它会补好：灯笼后面的手、伞后面的头发都是完整的。视差动起来的样子在 <b>动态_大全息视差_1080p60.mp4</b>。</p></div>')
a(img(28,'辉夜，舞台装，指着天，站在朱漆大盃里。字鱼游到她身边会自己分开。'))
a(img(30,'八千代，藤色和服，撑红伞，立在河的尽头。'))
a(two(img(23,'辉夜，原作和服，隔着月虹向街上伸手。'),img(27,'八千代，原作装束，雨街尽头张开双袖，章鱼趴在胸前。')))
a(two(img(25,'辉夜，毛衣，托着腮从屋顶后面看街上的人。'),img(26,'彩葉，大衣和透明伞，伸手接雨。隔着伞看得见云。')))
a(two(img(24,'彩葉，竹叶浴衣，跪坐在海面上捧着灯笼，倒影落在水里。'),img(29,'彩葉，机能装，抱着键盘从初见舞台上空跳起来。')))
a('<div class="t"><h3>什么时候出现</h3></div>')
a(tab(['时间','哪一张','作用'],[
 ['0:58–1:05','八千代，撑红伞','沿河飞的时候一直在正前方，给镜头一个目标。'],
 ['1:05–1:13','彩葉，海上捧灯','城掀开以后第一次看见外面的海，海上有人在等。'],
 ['1:13–1:16','彩葉，接雨','她手心的水珠和落进城里的雨是同一场雨。'],
 ['1:21–1:26','辉夜，向街上伸手','雨停，月虹升起，她在虹下面。'],
 ['1:56 起','彩葉，抱键盘跳起','初见 live。'],
 ['2:25–2:48','辉夜，指天','三人 live，她站在盃里唱最后一段副歌。']]))
a(pic(T+'31_十二张立绘全息总览.jpg','全部十二张：三位主角各四套。',1800))
a('<div class="t"><p>另外六张也画好、拆好了，留给 1:26 以后的段落：辉夜的毛衣和金鱼浴衣，彩葉的原作装束，八千代的原作装束、满月伞和神乐铃舞。同一个镜头里只放一位，不会让街上挤满人像。</p></div>')
a('<div class="t"><h2>人物和小伙伴</h2><p>按你说的，体素改成直接从 Tripo 底模转，眼睛和嘴都取自底模，格子也细了一倍多。</p></div>')
a(two(pic(D+'主人公/看样/3_かぐや_底模与体素对照.jpg','辉夜。左边底模，中间旧版，右边新版。'),pic(D+'主人公/看样/4_ヤチヨ_底模与体素对照.jpg','八千代。新版补上了胸前的章鱼、肩上的白色海蛞蝓和敞开的羽织。')))
a('<div class="t"><ul><li><b>彩葉：</b>还没做。她的底模文件没有到下载文件夹，拿到就能接着做。</li><li><b>FUSHI：</b>灰色带斑点的毛团子，已经做好。</li><li><b>萨卡班甲鱼：</b>灰色，八千代的坐骑。登录时在鸟居边候着，穿过水幕以后由它领路，带我们飞过折叠的城。</li><li><b>还缺的配饰：</b>辉夜背后的四片劈开的竹、彩葉的键盘和短鞘、八千代的红纸伞。</li><li><b>动作：</b>可以绑骨骼。做法是给 Tripo 底模绑骨、做动作，再每一帧重新转成体素，这样格子不会被拉歪。还没试过，先拿辉夜挥手做一次小测试。</li><li><b>其他人：</b>全部剪影。</li></ul></div>')
a(two(img(20,'萨卡班甲鱼的正脸。'),pic(D+'主人公/看样/8_FUSHI_四面.jpg','FUSHI 的四面。')))
a('<div class="t"><h2>彩蛋</h2></div>')
a(img(21,'顶屏整场都黑着，只在最后一段副歌的重拍上一起亮两秒，放我们自己的体素主角，用的已经是新版的脸。'))
a('''<div class="t"><p><b>原作 live 片段：</b>放在雨街的一块街屏上，三四秒，不改画面，几个剪影撑着伞停下来看。官方账号公开发布的片段，<a href="https://www.cho-kaguyahime.com/special/detail.html?id=1024">官方指南</a>允许非商业使用；Netflix 和 BD 的画面不允许上传。</p><p><b>《ワールドイズマイン》采样：</b>不压在正歌上，两首歌会打架。正歌结束后留几秒雨声，再从很远的地方传来几秒，像站在场馆外面听见的。</p><p><b>藏起来的：</b>海蛞蝓在全片出现三次，一次在电线杆竹的瓷瓶上，一次在登录湖的灯笼里，一次在八千代的肩上。</p></div>''')
a('''<div class="ask"><p><b>这两样需要你给文件：</b></p><ul><li>一段官方公开发布的 live 片段。</li><li><a href="https://piapro.jp/Cho_KaguyaHime">piapro</a> 上官方发布的「ワールドイズマイン CPK! Remix_Inst」，要用你自己的账号登录下载。它是伴奏，没有人声；想要有人声的，需要你自己手上的音源。</li></ul></div>''')
a('<div class="t"><h2>新分镜：0:00–1:26</h2><p>时间和重音跟着歌，没有动。最右一列是重点：每一镜怎么接到下一镜。</p></div>')
a(tab(['时间','画面','怎么接到下一镜'],[
 ['0:00–0:11','月面醒来，助跑，蹬地，砸出坑，直冲头顶正上方的地球。','<b>改：</b>没有后空翻。地球一直在画面正中，只变大。'],
 ['0:11–0:16','地球充满画面，擦过大气，画面四边烧起彩色的火。','我们成了流星。火光往后收成一条线。'],
 ['0:16–0:21','<b>保留水墨段。</b>那条线就是笔，一笔画出富士、松、鸟居、月。','最后一笔是一道竖，竖的末端就是电线杆的顶。原来这里淡到黑，现在不黑。'],
 ['0:21–0:23','重拍上砸中电线杆竹，彩光推开。','镜头跟着光往下，进地面。'],
 ['0:23–0:26','<b>保留土中跟拍。</b>','笋顶开地面，镜头和它一起出来，去掉中间的黑帧。'],
 ['0:26–0:34','竹林里拔节，一拍一节。到第五节横担打开，电线自己搭过来。','镜头贴着杆身一直往上，不停。'],
 ['0:34–0:46','穿云。从云底钻进去，再从云面出来。','<b>改：</b>原来是硬切到云上，现在真的穿过去。'],
 ['0:46–0:52','杆壁透出城的影子，裂缝往下跑，追着它到金襖。门开。','裂缝和门缝是同一条线，从缝里进去。'],
 ['0:52–0:58','登录湖。贴着灯笼滑向鸟居，手按上水幕。','<b>改：</b>原来是一片白，现在是穿过水幕。'],
 ['0:58–1:05','城从两边折到头顶。萨卡班甲鱼领路，沿河飞。','眼睛一直跟着它，转弯也跟着它，不再原地打转。河的尽头立着撑红伞的八千代。'],
 ['1:05–1:13','掀开。整张纸从头顶放下去，城成了一面弧墙。','镜头退到纸外，第一次看见外面的巨构，和海上捧灯的彩葉。'],
 ['1:13–1:16','<b>十个快闪改成一镜：</b>跟住一颗大水珠，每拍换一次焦点，水珠里、水珠外、城里的窗。','水珠落进城，碎成雨。'],
 ['1:16–1:21','纸拍在海上，浪推出去，撞上巨鸟居的脚，溅起来。','跟着浪走，不切。'],
 ['1:21–1:26','雨停，月虹升起，辉夜在虹下伸手。镜头退过巨鸟居的门洞，三级大小同框。','停在第一张图的构图上，接第 11 镜。']],'shots'))
a('<div class="t"><h3>1:26 以后，先定方向</h3><ul><li>初见 live 放在原来“水下看月”的位置，1:56 起。</li><li>三人 live 放在 2:25–2:48，最后一段副歌落在大盃里，顶屏在这里亮。</li><li>其余沿用第六稿，等前段定了再细排。</li></ul></div>')
a('''<div class="t"><h2>现在还弱的地方</h2><ul><li>巨鸟居和金阁靠近了看，格子偏粗。要么镜头离它们三百米以上，要么重新雕一遍细的。我打算重雕鸟居，金阁保持距离。</li><li>远景里的城偏暗，层次糊在一起，灯还要再分主次。</li><li>湿街的反光还不够强。</li><li>笋顶开地面的那一下，新的石板粗样不好看，没有放进来，要重做。</li><li>大盃从高处往下看时，最远的海面有一道不自然的横带。</li><li>电线杆竹的叶子偏亮、偏绿，要压下来一点。</li><li>萨卡班甲鱼在官方公开片段里没找到正面镜头，现在的样子依据的是你仓库里的贴纸。你要是记得它在正片的哪一段，告诉我时间就行。</li><li>八千代的满月伞那张没有画出我要的十二单，还是她自己的衣服。</li><li>彩葉的机能装颜色深，全息里会偏暗、偏透。</li></ul>
<h2>制作顺序</h2><ol><li>开场这条线，0:00–0:58。改动最大，也最值得先看。</li><li>折叠的城到月虹，0:58–1:26。</li><li>两座舞台和 1:26 以后。</li></ol><p>每段都是 1080p、60 帧，带歌带字，另发一份手机能直接打开的 MP4。人物体素做完先单独给你看，点头了才放进片子。</p></div>''')
html='<!DOCTYPE html><html lang="zh-CN"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>《朔望》导演方案 · 第七稿</title><style>'+css+'</style></head><body><main>'+'\n'.join(b)+'</main></body></html>'
open(D+'导演方案_第七稿.html','w').write(html); print(len(html)//1024,'KB')
