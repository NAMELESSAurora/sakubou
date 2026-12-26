# 锦鲤本体：放样 + 头部细节 → 体素重构 → 平滑。沿 +X 头→尾（s=0..1），Z 朝上，单位为体长
import bpy, bmesh, math, struct, sys
from mathutils import Vector, noise
OUT=sys.argv[sys.argv.index('--')+1:]
bpy.ops.wm.read_factory_settings(use_empty=True)
def ss(a,b,x):
    t=max(0,min(1,(x-a)/(b-a))); return t*t*(3-2*t)
# 实测比例：体高 0.25L、体宽 0.17L 最大在 0.36L；吻钝圆、额微隆、尾柄 0.09L
def interp(tb,x):
    for i in range(len(tb)-1):
        a,b=tb[i],tb[i+1]
        if x<=b[0]:
            t=(x-a[0])/(b[0]-a[0]); p0=tb[max(0,i-1)]; p3=tb[min(len(tb)-1,i+2)]
            m0=(b[1]-p0[1])/max(1e-6,b[0]-p0[0])*(b[0]-a[0]); m1=(p3[1]-a[1])/max(1e-6,p3[0]-a[0])*(b[0]-a[0])
            return (2*t**3-3*t*t+1)*a[1]+(t**3-2*t*t+t)*m0+(-2*t**3+3*t*t)*b[1]+(t**3-t*t)*m1
    return tb[-1][1]
TOP=[(0,.004),(.015,.022),(.04,.038),(.08,.057),(.13,.075),(.20,.094),(.28,.107),(.38,.112),(.50,.102),(.62,.083),(.74,.061),(.86,.045),(.94,.040),(1.0,.030),(1.05,.004)]
BOT=[(0,.006),(.015,.024),(.04,.037),(.08,.050),(.13,.062),(.20,.077),(.28,.088),(.38,.094),(.50,.088),(.62,.069),(.74,.050),(.86,.039),(.94,.036),(1.0,.028),(1.05,.004)]
WID=[(0,.006),(.015,.026),(.04,.040),(.08,.052),(.13,.063),(.20,.074),(.28,.080),(.38,.080),(.50,.071),(.62,.055),(.74,.038),(.86,.024),(.94,.017),(1.0,.011),(1.05,.002)]
bm=bmesh.new(); NS,NA=150,72; rows=[]
for i in range(NS+1):
    s=1.05*(i/NS)**1.25; t=interp(TOP,s); b=interp(BOT,s); w=interp(WID,s); cz=-.010*(1-ss(0,.14,s)); row=[]
    for j in range(NA):
        a=2*math.pi*j/NA; ca,sa=math.cos(a),math.sin(a)
        e=.90; y=math.copysign(abs(sa)**e,sa)*w; z=(math.copysign(abs(ca)**e,ca))*(t if ca>0 else b)+cz
        # 鳃盖：0.205L 处收一道弧形台阶，后缘弧线随高度弯曲
        ang=abs(sa); arc=.212-.050*(z/.09)**2; d=s-arc; side=ss(.30,.75,ang)
        rise=.0062*ss(-.075,-.004,d)*(1-ss(-.003,.0035,d))*side
        # 颊部内收、眼上棱微隆
        cheek=-.0032*math.exp(-((s-.125)/.030)**2)*math.exp(-((z+.004)/.022)**2)*side
        brow=.0040*math.exp(-((s-.082)/.026)**2)*math.exp(-((z-.034)/.012)**2)*side
        k=1+(rise+cheek+brow)/max(.012,math.hypot(y,z-cz)); row.append(bm.verts.new((s,y*k,cz+(z-cz)*k)))
    rows.append(row)
for i in range(NS):
    for j in range(NA): bm.faces.new((rows[i][j],rows[i][(j+1)%NA],rows[i+1][(j+1)%NA],rows[i+1][j]))
bm.faces.new(rows[0][::-1]); bm.faces.new(rows[-1]); bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
me=bpy.data.meshes.new('body'); bm.to_mesh(me); bm.free(); body=bpy.data.objects.new('body',me); C=bpy.context.collection; C.objects.link(body)
parts=[body]
def ell(loc,r,rot=(0,0,0)):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=32,ring_count=20,radius=1,location=loc,rotation=rot); o=bpy.context.object; o.scale=r; parts.append(o); return o
def tor(loc,R,r,rot,sc):
    bpy.ops.mesh.primitive_torus_add(major_radius=R,minor_radius=r,major_segments=48,minor_segments=12,location=loc,rotation=rot); o=bpy.context.object; o.scale=sc; parts.append(o); return o
# 口：略朝下前方的厚唇环
tor((.0085,0,-.0165),.0165,.0062,(0,math.radians(62),0),(.78,1.05,1))
for sg in (-1,1):
    ell((.083,sg*.0475,.0150),(.0195,.0085,.0175))      # 眼眶
    ell((.040,sg*.0245,.0215),(.0060,.0040,.0050))      # 鼻瓣
    ell((.030,sg*.0300,-.0215),(.0110,.0070,.0070))     # 口角（长须根）
bpy.ops.object.select_all(action='DESELECT')
for o in parts: o.select_set(True)
bpy.context.view_layer.objects.active=body; bpy.ops.object.transform_apply(location=True,rotation=True,scale=True); bpy.ops.object.join(); o=body
def mod(t,**k):
    m=o.modifiers.new(t,t)
    for a,b in k.items(): setattr(m,a,b)
    bpy.ops.object.modifier_apply(modifier=m.name)
mod('REMESH',mode='VOXEL',voxel_size=.0021,adaptivity=0); mod('SMOOTH',factor=.5,iterations=5)
# 口裂：细窄凹陷
for v in o.data.vertices:
    p=v.co; r=math.hypot((p.x-.0045)/.010,p.y/.0165)
    if r<1 and p.x<.02: v.co.x+=.0046*math.exp(-((p.z+.0170)/.0022)**2)*(1-r*r)
mod('DECIMATE',ratio=float(OUT[1]) if len(OUT)>1 else .16)
me=o.data; me.shade_smooth(); me.calc_loop_triangles(); print('KOI',len(me.vertices),len(me.loop_triangles))
with open(OUT[0]+'/koi_body.bin','wb') as f:
    f.write(struct.pack('<II',len(me.vertices),len(me.loop_triangles)))
    for v in me.vertices: f.write(struct.pack('<6f',v.co.x,v.co.y,v.co.z,*v.normal))
    for t in me.loop_triangles: f.write(struct.pack('<3I',*t.vertices))
# 检视图
sc=bpy.context.scene; sc.render.engine='BLENDER_WORKBENCH'; sc.display.shading.light='MATCAP'; sc.display.shading.show_cavity=True; sc.display.shading.cavity_type='BOTH'; sc.render.resolution_x=1400; sc.render.resolution_y=560
cam=bpy.data.objects.new('c',bpy.data.cameras.new('c')); C.objects.link(cam); sc.camera=cam; cam.data.type='ORTHO'
def shot(n,loc,look,sz):
    cam.location=loc; cam.rotation_euler=(Vector(look)-Vector(loc)).to_track_quat('-Z','Y').to_euler(); cam.data.ortho_scale=sz; sc.render.filepath=OUT[0]+'/'+n; bpy.ops.render.render(write_still=True)
shot('koi_side.png',(.52,-3,0),(.52,0,0),1.15); shot('koi_head.png',(-1.1,-1.6,.5),(.11,0,0),.36)
