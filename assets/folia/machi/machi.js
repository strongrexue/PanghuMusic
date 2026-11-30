var Vr={LEFT:0,MIDDLE:1,RIGHT:2,ROTATE:0,DOLLY:1,PAN:2},Wr={ROTATE:0,PAN:1,DOLLY_PAN:2,DOLLY_ROTATE:3},qp=0,gd=1,Zp=2;var vs=1,jp=2,ho=3,dr=0,jn=1,wn=2,Ai=0,fr=1,$t=2,xd=3,vd=4,Jp=5;var Dr=100,Qp=101,$p=102,em=103,tm=104,nm=200,im=201,rm=202,sm=203,kl=204,Gl=205,om=206,am=207,lm=208,cm=209,hm=210,um=211,dm=212,fm=213,pm=214,Vl=0,Wl=1,Xl=2,ds=3,Yl=4,Kl=5,ql=6,Zl=7,yd=0,mm=1,gm=2,Gi=0,bd=1,Md=2,Sd=3,Ed=4,_d=5,Td=6,ys=7;var wd=300,Xr=301,bs=302,Rc=303,Cc=304,Aa=306,jl=1e3,Ti=1001,Jl=1002,Zt=1003,xm=1004;var Ra=1005;var xn=1006,Pc=1007;var er=1008;var Ln=1009,Ad=1010,Rd=1011,uo=1012,Lc=1013,vi=1014,Ri=1015,Kt=1016,Ic=1017,Dc=1018,fo=1020,Cd=35902,Pd=35899,Ld=1021,Id=1022,Ci=1023,Qi=1026,Yr=1027,po=1028,Bc=1029,Kr=1030,Fc=1031;var Nc=1033,Ca=33776,Pa=33777,La=33778,Ia=33779,Oc=35840,Uc=35841,Hc=35842,zc=35843,kc=36196,Gc=37492,Vc=37496,Wc=37488,Xc=37489,Da=37490,Yc=37491,Kc=37808,qc=37809,Zc=37810,jc=37811,Jc=37812,Qc=37813,$c=37814,eh=37815,th=37816,nh=37817,ih=37818,rh=37819,sh=37820,oh=37821,ah=36492,lh=36494,ch=36495,hh=36283,uh=36284,Ba=36285,dh=36286;var $o=2300,Ql=2301,zl=2302,td=2303,nd=2400,id=2401,rd=2402;var vm=3200;var fh=0,ym=1,In="",Gt="srgb",ea="srgb-linear",ta="linear",Lt="srgb";var hs=7680;var sd=519,bm=512,Mm=513,Sm=514,ph=515,Em=516,_m=517,mh=518,Tm=519,od=35044;var Dd="300 es",Oi=2e3,no=2001;function jv(i){for(let e=i.length-1;e>=0;--e)if(i[e]>=65535)return!0;return!1}function Jv(i){return ArrayBuffer.isView(i)&&!(i instanceof DataView)}function na(i){return document.createElementNS("http://www.w3.org/1999/xhtml",i)}function wm(){let i=na("canvas");return i.style.display="block",i}var fp={},io=null;function Bd(...i){let e="THREE."+i.shift();io?io("log",e,...i):console.log(e,...i)}function Am(i){let e=i[0];if(typeof e=="string"&&e.startsWith("TSL:")){let t=i[1];t&&t.isStackTrace?i[0]+=" "+t.getLocation():i[1]='Stack trace not available. Enable "THREE.Node.captureStackTrace" to capture stack traces.'}return i}function Xe(...i){i=Am(i);let e="THREE."+i.shift();if(io)io("warn",e,...i);else{let t=i[0];t&&t.isStackTrace?console.warn(t.getError(e)):console.warn(e,...i)}}function et(...i){i=Am(i);let e="THREE."+i.shift();if(io)io("error",e,...i);else{let t=i[0];t&&t.isStackTrace?console.error(t.getError(e)):console.error(e,...i)}}function us(...i){let e=i.join(" ");e in fp||(fp[e]=!0,Xe(...i))}function Rm(i,e,t){return new Promise(function(n,r){function s(){switch(i.clientWaitSync(e,i.SYNC_FLUSH_COMMANDS_BIT,0)){case i.WAIT_FAILED:r();break;case i.TIMEOUT_EXPIRED:setTimeout(s,t);break;default:n()}}setTimeout(s,t)})}var Cm={[Vl]:Wl,[Xl]:ql,[Yl]:Zl,[ds]:Kl,[Wl]:Vl,[ql]:Xl,[Zl]:Yl,[Kl]:ds},Ui=class{addEventListener(e,t){this._listeners===void 0&&(this._listeners={});let n=this._listeners;n[e]===void 0&&(n[e]=[]),n[e].indexOf(t)===-1&&n[e].push(t)}hasEventListener(e,t){let n=this._listeners;return n===void 0?!1:n[e]!==void 0&&n[e].indexOf(t)!==-1}removeEventListener(e,t){let n=this._listeners;if(n===void 0)return;let r=n[e];if(r!==void 0){let s=r.indexOf(t);s!==-1&&r.splice(s,1)}}dispatchEvent(e){let t=this._listeners;if(t===void 0)return;let n=t[e.type];if(n!==void 0){e.target=this;let r=n.slice(0);for(let s=0,o=r.length;s<o;s++)r[s].call(this,e);e.target=null}}},On=["00","01","02","03","04","05","06","07","08","09","0a","0b","0c","0d","0e","0f","10","11","12","13","14","15","16","17","18","19","1a","1b","1c","1d","1e","1f","20","21","22","23","24","25","26","27","28","29","2a","2b","2c","2d","2e","2f","30","31","32","33","34","35","36","37","38","39","3a","3b","3c","3d","3e","3f","40","41","42","43","44","45","46","47","48","49","4a","4b","4c","4d","4e","4f","50","51","52","53","54","55","56","57","58","59","5a","5b","5c","5d","5e","5f","60","61","62","63","64","65","66","67","68","69","6a","6b","6c","6d","6e","6f","70","71","72","73","74","75","76","77","78","79","7a","7b","7c","7d","7e","7f","80","81","82","83","84","85","86","87","88","89","8a","8b","8c","8d","8e","8f","90","91","92","93","94","95","96","97","98","99","9a","9b","9c","9d","9e","9f","a0","a1","a2","a3","a4","a5","a6","a7","a8","a9","aa","ab","ac","ad","ae","af","b0","b1","b2","b3","b4","b5","b6","b7","b8","b9","ba","bb","bc","bd","be","bf","c0","c1","c2","c3","c4","c5","c6","c7","c8","c9","ca","cb","cc","cd","ce","cf","d0","d1","d2","d3","d4","d5","d6","d7","d8","d9","da","db","dc","dd","de","df","e0","e1","e2","e3","e4","e5","e6","e7","e8","e9","ea","eb","ec","ed","ee","ef","f0","f1","f2","f3","f4","f5","f6","f7","f8","f9","fa","fb","fc","fd","fe","ff"],pp=1234567,Zo=Math.PI/180,fs=180/Math.PI;function Ms(){let i=Math.random()*4294967295|0,e=Math.random()*4294967295|0,t=Math.random()*4294967295|0,n=Math.random()*4294967295|0;return(On[i&255]+On[i>>8&255]+On[i>>16&255]+On[i>>24&255]+"-"+On[e&255]+On[e>>8&255]+"-"+On[e>>16&15|64]+On[e>>24&255]+"-"+On[t&63|128]+On[t>>8&255]+"-"+On[t>>16&255]+On[t>>24&255]+On[n&255]+On[n>>8&255]+On[n>>16&255]+On[n>>24&255]).toLowerCase()}function vt(i,e,t){return Math.max(e,Math.min(t,i))}function Fd(i,e){return(i%e+e)%e}function Qv(i,e,t,n,r){return n+(i-e)*(r-n)/(t-e)}function $v(i,e,t){return i!==e?(t-i)/(e-i):0}function jo(i,e,t){return(1-t)*i+t*e}function ey(i,e,t,n){return jo(i,e,1-Math.exp(-t*n))}function ty(i,e=1){return e-Math.abs(Fd(i,e*2)-e)}function ny(i,e,t){return i<=e?0:i>=t?1:(i=(i-e)/(t-e),i*i*(3-2*i))}function iy(i,e,t){return i<=e?0:i>=t?1:(i=(i-e)/(t-e),i*i*i*(i*(i*6-15)+10))}function ry(i,e){return i+Math.floor(Math.random()*(e-i+1))}function sy(i,e){return i+Math.random()*(e-i)}function oy(i){return i*(.5-Math.random())}function ay(i){i!==void 0&&(pp=i);let e=pp+=1831565813;return e=Math.imul(e^e>>>15,e|1),e^=e+Math.imul(e^e>>>7,e|61),((e^e>>>14)>>>0)/4294967296}function ly(i){return i*Zo}function cy(i){return i*fs}function hy(i){return(i&i-1)===0&&i!==0}function uy(i){return Math.pow(2,Math.ceil(Math.log(i)/Math.LN2))}function dy(i){return Math.pow(2,Math.floor(Math.log(i)/Math.LN2))}function fy(i,e,t,n,r){let s=Math.cos,o=Math.sin,a=s(t/2),l=o(t/2),c=s((e+n)/2),h=o((e+n)/2),d=s((e-n)/2),u=o((e-n)/2),f=s((n-e)/2),p=o((n-e)/2);switch(r){case"XYX":i.set(a*h,l*d,l*u,a*c);break;case"YZY":i.set(l*u,a*h,l*d,a*c);break;case"ZXZ":i.set(l*d,l*u,a*h,a*c);break;case"XZX":i.set(a*h,l*p,l*f,a*c);break;case"YXY":i.set(l*f,a*h,l*p,a*c);break;case"ZYZ":i.set(l*p,l*f,a*h,a*c);break;default:Xe("MathUtils: .setQuaternionFromProperEuler() encountered an unknown order: "+r)}}function eo(i,e){switch(e.constructor){case Float32Array:return i;case Uint32Array:return i/4294967295;case Uint16Array:return i/65535;case Uint8Array:return i/255;case Int32Array:return Math.max(i/2147483647,-1);case Int16Array:return Math.max(i/32767,-1);case Int8Array:return Math.max(i/127,-1);default:throw new Error("THREE.MathUtils: Invalid component type.")}}function qn(i,e){switch(e.constructor){case Float32Array:return i;case Uint32Array:return Math.round(i*4294967295);case Uint16Array:return Math.round(i*65535);case Uint8Array:return Math.round(i*255);case Int32Array:return Math.round(i*2147483647);case Int16Array:return Math.round(i*32767);case Int8Array:return Math.round(i*127);default:throw new Error("THREE.MathUtils: Invalid component type.")}}var Nd={DEG2RAD:Zo,RAD2DEG:fs,generateUUID:Ms,clamp:vt,euclideanModulo:Fd,mapLinear:Qv,inverseLerp:$v,lerp:jo,damp:ey,pingpong:ty,smoothstep:ny,smootherstep:iy,randInt:ry,randFloat:sy,randFloatSpread:oy,seededRandom:ay,degToRad:ly,radToDeg:cy,isPowerOfTwo:hy,ceilPowerOfTwo:uy,floorPowerOfTwo:dy,setQuaternionFromProperEuler:fy,normalize:qn,denormalize:eo},Y=class i{static{i.prototype.isVector2=!0}constructor(e=0,t=0){this.x=e,this.y=t}get width(){return this.x}set width(e){this.x=e}get height(){return this.y}set height(e){this.y=e}set(e,t){return this.x=e,this.y=t,this}setScalar(e){return this.x=e,this.y=e,this}setX(e){return this.x=e,this}setY(e){return this.y=e,this}setComponent(e,t){switch(e){case 0:this.x=t;break;case 1:this.y=t;break;default:throw new Error("THREE.Vector2: index is out of range: "+e)}return this}getComponent(e){switch(e){case 0:return this.x;case 1:return this.y;default:throw new Error("THREE.Vector2: index is out of range: "+e)}}clone(){return new this.constructor(this.x,this.y)}copy(e){return this.x=e.x,this.y=e.y,this}add(e){return this.x+=e.x,this.y+=e.y,this}addScalar(e){return this.x+=e,this.y+=e,this}addVectors(e,t){return this.x=e.x+t.x,this.y=e.y+t.y,this}addScaledVector(e,t){return this.x+=e.x*t,this.y+=e.y*t,this}sub(e){return this.x-=e.x,this.y-=e.y,this}subScalar(e){return this.x-=e,this.y-=e,this}subVectors(e,t){return this.x=e.x-t.x,this.y=e.y-t.y,this}multiply(e){return this.x*=e.x,this.y*=e.y,this}multiplyScalar(e){return this.x*=e,this.y*=e,this}divide(e){return this.x/=e.x,this.y/=e.y,this}divideScalar(e){return this.multiplyScalar(1/e)}applyMatrix3(e){let t=this.x,n=this.y,r=e.elements;return this.x=r[0]*t+r[3]*n+r[6],this.y=r[1]*t+r[4]*n+r[7],this}min(e){return this.x=Math.min(this.x,e.x),this.y=Math.min(this.y,e.y),this}max(e){return this.x=Math.max(this.x,e.x),this.y=Math.max(this.y,e.y),this}clamp(e,t){return this.x=vt(this.x,e.x,t.x),this.y=vt(this.y,e.y,t.y),this}clampScalar(e,t){return this.x=vt(this.x,e,t),this.y=vt(this.y,e,t),this}clampLength(e,t){let n=this.length();return this.divideScalar(n||1).multiplyScalar(vt(n,e,t))}floor(){return this.x=Math.floor(this.x),this.y=Math.floor(this.y),this}ceil(){return this.x=Math.ceil(this.x),this.y=Math.ceil(this.y),this}round(){return this.x=Math.round(this.x),this.y=Math.round(this.y),this}roundToZero(){return this.x=Math.trunc(this.x),this.y=Math.trunc(this.y),this}negate(){return this.x=-this.x,this.y=-this.y,this}dot(e){return this.x*e.x+this.y*e.y}cross(e){return this.x*e.y-this.y*e.x}lengthSq(){return this.x*this.x+this.y*this.y}length(){return Math.sqrt(this.x*this.x+this.y*this.y)}manhattanLength(){return Math.abs(this.x)+Math.abs(this.y)}normalize(){return this.divideScalar(this.length()||1)}angle(){return Math.atan2(-this.y,-this.x)+Math.PI}angleTo(e){let t=Math.sqrt(this.lengthSq()*e.lengthSq());if(t===0)return Math.PI/2;let n=this.dot(e)/t;return Math.acos(vt(n,-1,1))}distanceTo(e){return Math.sqrt(this.distanceToSquared(e))}distanceToSquared(e){let t=this.x-e.x,n=this.y-e.y;return t*t+n*n}manhattanDistanceTo(e){return Math.abs(this.x-e.x)+Math.abs(this.y-e.y)}setLength(e){return this.normalize().multiplyScalar(e)}lerp(e,t){return this.x+=(e.x-this.x)*t,this.y+=(e.y-this.y)*t,this}lerpVectors(e,t,n){return this.x=e.x+(t.x-e.x)*n,this.y=e.y+(t.y-e.y)*n,this}equals(e){return e.x===this.x&&e.y===this.y}fromArray(e,t=0){return this.x=e[t],this.y=e[t+1],this}toArray(e=[],t=0){return e[t]=this.x,e[t+1]=this.y,e}fromBufferAttribute(e,t){return this.x=e.getX(t),this.y=e.getY(t),this}rotateAround(e,t){let n=Math.cos(t),r=Math.sin(t),s=this.x-e.x,o=this.y-e.y;return this.x=s*n-o*r+e.x,this.y=s*r+o*n+e.y,this}random(){return this.x=Math.random(),this.y=Math.random(),this}*[Symbol.iterator](){yield this.x,yield this.y}},Cn=class{constructor(e=0,t=0,n=0,r=1){this.isQuaternion=!0,this._x=e,this._y=t,this._z=n,this._w=r}static slerpFlat(e,t,n,r,s,o,a){let l=n[r+0],c=n[r+1],h=n[r+2],d=n[r+3],u=s[o+0],f=s[o+1],p=s[o+2],x=s[o+3];if(d!==x||l!==u||c!==f||h!==p){let g=l*u+c*f+h*p+d*x;g<0&&(u=-u,f=-f,p=-p,x=-x,g=-g);let m=1-a;if(g<.9995){let y=Math.acos(g),S=Math.sin(y);m=Math.sin(m*y)/S,a=Math.sin(a*y)/S,l=l*m+u*a,c=c*m+f*a,h=h*m+p*a,d=d*m+x*a}else{l=l*m+u*a,c=c*m+f*a,h=h*m+p*a,d=d*m+x*a;let y=1/Math.sqrt(l*l+c*c+h*h+d*d);l*=y,c*=y,h*=y,d*=y}}e[t]=l,e[t+1]=c,e[t+2]=h,e[t+3]=d}static multiplyQuaternionsFlat(e,t,n,r,s,o){let a=n[r],l=n[r+1],c=n[r+2],h=n[r+3],d=s[o],u=s[o+1],f=s[o+2],p=s[o+3];return e[t]=a*p+h*d+l*f-c*u,e[t+1]=l*p+h*u+c*d-a*f,e[t+2]=c*p+h*f+a*u-l*d,e[t+3]=h*p-a*d-l*u-c*f,e}get x(){return this._x}set x(e){this._x=e,this._onChangeCallback()}get y(){return this._y}set y(e){this._y=e,this._onChangeCallback()}get z(){return this._z}set z(e){this._z=e,this._onChangeCallback()}get w(){return this._w}set w(e){this._w=e,this._onChangeCallback()}set(e,t,n,r){return this._x=e,this._y=t,this._z=n,this._w=r,this._onChangeCallback(),this}clone(){return new this.constructor(this._x,this._y,this._z,this._w)}copy(e){return this._x=e.x,this._y=e.y,this._z=e.z,this._w=e.w,this._onChangeCallback(),this}setFromEuler(e,t=!0){let n=e._x,r=e._y,s=e._z,o=e._order,a=Math.cos,l=Math.sin,c=a(n/2),h=a(r/2),d=a(s/2),u=l(n/2),f=l(r/2),p=l(s/2);switch(o){case"XYZ":this._x=u*h*d+c*f*p,this._y=c*f*d-u*h*p,this._z=c*h*p+u*f*d,this._w=c*h*d-u*f*p;break;case"YXZ":this._x=u*h*d+c*f*p,this._y=c*f*d-u*h*p,this._z=c*h*p-u*f*d,this._w=c*h*d+u*f*p;break;case"ZXY":this._x=u*h*d-c*f*p,this._y=c*f*d+u*h*p,this._z=c*h*p+u*f*d,this._w=c*h*d-u*f*p;break;case"ZYX":this._x=u*h*d-c*f*p,this._y=c*f*d+u*h*p,this._z=c*h*p-u*f*d,this._w=c*h*d+u*f*p;break;case"YZX":this._x=u*h*d+c*f*p,this._y=c*f*d+u*h*p,this._z=c*h*p-u*f*d,this._w=c*h*d-u*f*p;break;case"XZY":this._x=u*h*d-c*f*p,this._y=c*f*d-u*h*p,this._z=c*h*p+u*f*d,this._w=c*h*d+u*f*p;break;default:Xe("Quaternion: .setFromEuler() encountered an unknown order: "+o)}return t===!0&&this._onChangeCallback(),this}setFromAxisAngle(e,t){let n=t/2,r=Math.sin(n);return this._x=e.x*r,this._y=e.y*r,this._z=e.z*r,this._w=Math.cos(n),this._onChangeCallback(),this}setFromRotationMatrix(e){let t=e.elements,n=t[0],r=t[4],s=t[8],o=t[1],a=t[5],l=t[9],c=t[2],h=t[6],d=t[10],u=n+a+d;if(u>0){let f=.5/Math.sqrt(u+1);this._w=.25/f,this._x=(h-l)*f,this._y=(s-c)*f,this._z=(o-r)*f}else if(n>a&&n>d){let f=2*Math.sqrt(1+n-a-d);this._w=(h-l)/f,this._x=.25*f,this._y=(r+o)/f,this._z=(s+c)/f}else if(a>d){let f=2*Math.sqrt(1+a-n-d);this._w=(s-c)/f,this._x=(r+o)/f,this._y=.25*f,this._z=(l+h)/f}else{let f=2*Math.sqrt(1+d-n-a);this._w=(o-r)/f,this._x=(s+c)/f,this._y=(l+h)/f,this._z=.25*f}return this._onChangeCallback(),this}setFromUnitVectors(e,t){let n=e.dot(t)+1;return n<1e-8?(n=0,Math.abs(e.x)>Math.abs(e.z)?(this._x=-e.y,this._y=e.x,this._z=0,this._w=n):(this._x=0,this._y=-e.z,this._z=e.y,this._w=n)):(this._x=e.y*t.z-e.z*t.y,this._y=e.z*t.x-e.x*t.z,this._z=e.x*t.y-e.y*t.x,this._w=n),this.normalize()}angleTo(e){return 2*Math.acos(Math.abs(vt(this.dot(e),-1,1)))}rotateTowards(e,t){let n=this.angleTo(e);if(n===0)return this;let r=Math.min(1,t/n);return this.slerp(e,r),this}identity(){return this.set(0,0,0,1)}invert(){return this.conjugate()}conjugate(){return this._x*=-1,this._y*=-1,this._z*=-1,this._onChangeCallback(),this}dot(e){return this._x*e._x+this._y*e._y+this._z*e._z+this._w*e._w}lengthSq(){return this._x*this._x+this._y*this._y+this._z*this._z+this._w*this._w}length(){return Math.sqrt(this._x*this._x+this._y*this._y+this._z*this._z+this._w*this._w)}normalize(){let e=this.length();return e===0?(this._x=0,this._y=0,this._z=0,this._w=1):(e=1/e,this._x=this._x*e,this._y=this._y*e,this._z=this._z*e,this._w=this._w*e),this._onChangeCallback(),this}multiply(e){return this.multiplyQuaternions(this,e)}premultiply(e){return this.multiplyQuaternions(e,this)}multiplyQuaternions(e,t){let n=e._x,r=e._y,s=e._z,o=e._w,a=t._x,l=t._y,c=t._z,h=t._w;return this._x=n*h+o*a+r*c-s*l,this._y=r*h+o*l+s*a-n*c,this._z=s*h+o*c+n*l-r*a,this._w=o*h-n*a-r*l-s*c,this._onChangeCallback(),this}slerp(e,t){let n=e._x,r=e._y,s=e._z,o=e._w,a=this.dot(e);a<0&&(n=-n,r=-r,s=-s,o=-o,a=-a);let l=1-t;if(a<.9995){let c=Math.acos(a),h=Math.sin(c);l=Math.sin(l*c)/h,t=Math.sin(t*c)/h,this._x=this._x*l+n*t,this._y=this._y*l+r*t,this._z=this._z*l+s*t,this._w=this._w*l+o*t,this._onChangeCallback()}else this._x=this._x*l+n*t,this._y=this._y*l+r*t,this._z=this._z*l+s*t,this._w=this._w*l+o*t,this.normalize();return this}slerpQuaternions(e,t,n){return this.copy(e).slerp(t,n)}random(){let e=2*Math.PI*Math.random(),t=2*Math.PI*Math.random(),n=Math.random(),r=Math.sqrt(1-n),s=Math.sqrt(n);return this.set(r*Math.sin(e),r*Math.cos(e),s*Math.sin(t),s*Math.cos(t))}equals(e){return e._x===this._x&&e._y===this._y&&e._z===this._z&&e._w===this._w}fromArray(e,t=0){return this._x=e[t],this._y=e[t+1],this._z=e[t+2],this._w=e[t+3],this._onChangeCallback(),this}toArray(e=[],t=0){return e[t]=this._x,e[t+1]=this._y,e[t+2]=this._z,e[t+3]=this._w,e}fromBufferAttribute(e,t){return this._x=e.getX(t),this._y=e.getY(t),this._z=e.getZ(t),this._w=e.getW(t),this._onChangeCallback(),this}toJSON(){return this.toArray()}_onChange(e){return this._onChangeCallback=e,this}_onChangeCallback(){}*[Symbol.iterator](){yield this._x,yield this._y,yield this._z,yield this._w}},_=class i{static{i.prototype.isVector3=!0}constructor(e=0,t=0,n=0){this.x=e,this.y=t,this.z=n}set(e,t,n){return n===void 0&&(n=this.z),this.x=e,this.y=t,this.z=n,this}setScalar(e){return this.x=e,this.y=e,this.z=e,this}setX(e){return this.x=e,this}setY(e){return this.y=e,this}setZ(e){return this.z=e,this}setComponent(e,t){switch(e){case 0:this.x=t;break;case 1:this.y=t;break;case 2:this.z=t;break;default:throw new Error("THREE.Vector3: index is out of range: "+e)}return this}getComponent(e){switch(e){case 0:return this.x;case 1:return this.y;case 2:return this.z;default:throw new Error("THREE.Vector3: index is out of range: "+e)}}clone(){return new this.constructor(this.x,this.y,this.z)}copy(e){return this.x=e.x,this.y=e.y,this.z=e.z,this}add(e){return this.x+=e.x,this.y+=e.y,this.z+=e.z,this}addScalar(e){return this.x+=e,this.y+=e,this.z+=e,this}addVectors(e,t){return this.x=e.x+t.x,this.y=e.y+t.y,this.z=e.z+t.z,this}addScaledVector(e,t){return this.x+=e.x*t,this.y+=e.y*t,this.z+=e.z*t,this}sub(e){return this.x-=e.x,this.y-=e.y,this.z-=e.z,this}subScalar(e){return this.x-=e,this.y-=e,this.z-=e,this}subVectors(e,t){return this.x=e.x-t.x,this.y=e.y-t.y,this.z=e.z-t.z,this}multiply(e){return this.x*=e.x,this.y*=e.y,this.z*=e.z,this}multiplyScalar(e){return this.x*=e,this.y*=e,this.z*=e,this}multiplyVectors(e,t){return this.x=e.x*t.x,this.y=e.y*t.y,this.z=e.z*t.z,this}applyEuler(e){return this.applyQuaternion(mp.setFromEuler(e))}applyAxisAngle(e,t){return this.applyQuaternion(mp.setFromAxisAngle(e,t))}applyMatrix3(e){let t=this.x,n=this.y,r=this.z,s=e.elements;return this.x=s[0]*t+s[3]*n+s[6]*r,this.y=s[1]*t+s[4]*n+s[7]*r,this.z=s[2]*t+s[5]*n+s[8]*r,this}applyNormalMatrix(e){return this.applyMatrix3(e).normalize()}applyMatrix4(e){let t=this.x,n=this.y,r=this.z,s=e.elements,o=1/(s[3]*t+s[7]*n+s[11]*r+s[15]);return this.x=(s[0]*t+s[4]*n+s[8]*r+s[12])*o,this.y=(s[1]*t+s[5]*n+s[9]*r+s[13])*o,this.z=(s[2]*t+s[6]*n+s[10]*r+s[14])*o,this}applyQuaternion(e){let t=this.x,n=this.y,r=this.z,s=e.x,o=e.y,a=e.z,l=e.w,c=2*(o*r-a*n),h=2*(a*t-s*r),d=2*(s*n-o*t);return this.x=t+l*c+o*d-a*h,this.y=n+l*h+a*c-s*d,this.z=r+l*d+s*h-o*c,this}project(e){return this.applyMatrix4(e.matrixWorldInverse).applyMatrix4(e.projectionMatrix)}unproject(e){return this.applyMatrix4(e.projectionMatrixInverse).applyMatrix4(e.matrixWorld)}transformDirection(e){let t=this.x,n=this.y,r=this.z,s=e.elements;return this.x=s[0]*t+s[4]*n+s[8]*r,this.y=s[1]*t+s[5]*n+s[9]*r,this.z=s[2]*t+s[6]*n+s[10]*r,this.normalize()}divide(e){return this.x/=e.x,this.y/=e.y,this.z/=e.z,this}divideScalar(e){return this.multiplyScalar(1/e)}min(e){return this.x=Math.min(this.x,e.x),this.y=Math.min(this.y,e.y),this.z=Math.min(this.z,e.z),this}max(e){return this.x=Math.max(this.x,e.x),this.y=Math.max(this.y,e.y),this.z=Math.max(this.z,e.z),this}clamp(e,t){return this.x=vt(this.x,e.x,t.x),this.y=vt(this.y,e.y,t.y),this.z=vt(this.z,e.z,t.z),this}clampScalar(e,t){return this.x=vt(this.x,e,t),this.y=vt(this.y,e,t),this.z=vt(this.z,e,t),this}clampLength(e,t){let n=this.length();return this.divideScalar(n||1).multiplyScalar(vt(n,e,t))}floor(){return this.x=Math.floor(this.x),this.y=Math.floor(this.y),this.z=Math.floor(this.z),this}ceil(){return this.x=Math.ceil(this.x),this.y=Math.ceil(this.y),this.z=Math.ceil(this.z),this}round(){return this.x=Math.round(this.x),this.y=Math.round(this.y),this.z=Math.round(this.z),this}roundToZero(){return this.x=Math.trunc(this.x),this.y=Math.trunc(this.y),this.z=Math.trunc(this.z),this}negate(){return this.x=-this.x,this.y=-this.y,this.z=-this.z,this}dot(e){return this.x*e.x+this.y*e.y+this.z*e.z}lengthSq(){return this.x*this.x+this.y*this.y+this.z*this.z}length(){return Math.sqrt(this.x*this.x+this.y*this.y+this.z*this.z)}manhattanLength(){return Math.abs(this.x)+Math.abs(this.y)+Math.abs(this.z)}normalize(){return this.divideScalar(this.length()||1)}setLength(e){return this.normalize().multiplyScalar(e)}lerp(e,t){return this.x+=(e.x-this.x)*t,this.y+=(e.y-this.y)*t,this.z+=(e.z-this.z)*t,this}lerpVectors(e,t,n){return this.x=e.x+(t.x-e.x)*n,this.y=e.y+(t.y-e.y)*n,this.z=e.z+(t.z-e.z)*n,this}cross(e){return this.crossVectors(this,e)}crossVectors(e,t){let n=e.x,r=e.y,s=e.z,o=t.x,a=t.y,l=t.z;return this.x=r*l-s*a,this.y=s*o-n*l,this.z=n*a-r*o,this}projectOnVector(e){let t=e.lengthSq();if(t===0)return this.set(0,0,0);let n=e.dot(this)/t;return this.copy(e).multiplyScalar(n)}projectOnPlane(e){return Cu.copy(this).projectOnVector(e),this.sub(Cu)}reflect(e){return this.sub(Cu.copy(e).multiplyScalar(2*this.dot(e)))}angleTo(e){let t=Math.sqrt(this.lengthSq()*e.lengthSq());if(t===0)return Math.PI/2;let n=this.dot(e)/t;return Math.acos(vt(n,-1,1))}distanceTo(e){return Math.sqrt(this.distanceToSquared(e))}distanceToSquared(e){let t=this.x-e.x,n=this.y-e.y,r=this.z-e.z;return t*t+n*n+r*r}manhattanDistanceTo(e){return Math.abs(this.x-e.x)+Math.abs(this.y-e.y)+Math.abs(this.z-e.z)}setFromSpherical(e){return this.setFromSphericalCoords(e.radius,e.phi,e.theta)}setFromSphericalCoords(e,t,n){let r=Math.sin(t)*e;return this.x=r*Math.sin(n),this.y=Math.cos(t)*e,this.z=r*Math.cos(n),this}setFromCylindrical(e){return this.setFromCylindricalCoords(e.radius,e.theta,e.y)}setFromCylindricalCoords(e,t,n){return this.x=e*Math.sin(t),this.y=n,this.z=e*Math.cos(t),this}setFromMatrixPosition(e){let t=e.elements;return this.x=t[12],this.y=t[13],this.z=t[14],this}setFromMatrixScale(e){let t=this.setFromMatrixColumn(e,0).length(),n=this.setFromMatrixColumn(e,1).length(),r=this.setFromMatrixColumn(e,2).length();return this.x=t,this.y=n,this.z=r,this}setFromMatrixColumn(e,t){return this.fromArray(e.elements,t*4)}setFromMatrix3Column(e,t){return this.fromArray(e.elements,t*3)}setFromEuler(e){return this.x=e._x,this.y=e._y,this.z=e._z,this}setFromColor(e){return this.x=e.r,this.y=e.g,this.z=e.b,this}equals(e){return e.x===this.x&&e.y===this.y&&e.z===this.z}fromArray(e,t=0){return this.x=e[t],this.y=e[t+1],this.z=e[t+2],this}toArray(e=[],t=0){return e[t]=this.x,e[t+1]=this.y,e[t+2]=this.z,e}fromBufferAttribute(e,t){return this.x=e.getX(t),this.y=e.getY(t),this.z=e.getZ(t),this}random(){return this.x=Math.random(),this.y=Math.random(),this.z=Math.random(),this}randomDirection(){let e=Math.random()*Math.PI*2,t=Math.random()*2-1,n=Math.sqrt(1-t*t);return this.x=n*Math.cos(e),this.y=t,this.z=n*Math.sin(e),this}*[Symbol.iterator](){yield this.x,yield this.y,yield this.z}},Cu=new _,mp=new Cn,ot=class i{static{i.prototype.isMatrix3=!0}constructor(e,t,n,r,s,o,a,l,c){this.elements=[1,0,0,0,1,0,0,0,1],e!==void 0&&this.set(e,t,n,r,s,o,a,l,c)}set(e,t,n,r,s,o,a,l,c){let h=this.elements;return h[0]=e,h[1]=r,h[2]=a,h[3]=t,h[4]=s,h[5]=l,h[6]=n,h[7]=o,h[8]=c,this}identity(){return this.set(1,0,0,0,1,0,0,0,1),this}copy(e){let t=this.elements,n=e.elements;return t[0]=n[0],t[1]=n[1],t[2]=n[2],t[3]=n[3],t[4]=n[4],t[5]=n[5],t[6]=n[6],t[7]=n[7],t[8]=n[8],this}extractBasis(e,t,n){return e.setFromMatrix3Column(this,0),t.setFromMatrix3Column(this,1),n.setFromMatrix3Column(this,2),this}setFromMatrix4(e){let t=e.elements;return this.set(t[0],t[4],t[8],t[1],t[5],t[9],t[2],t[6],t[10]),this}multiply(e){return this.multiplyMatrices(this,e)}premultiply(e){return this.multiplyMatrices(e,this)}multiplyMatrices(e,t){let n=e.elements,r=t.elements,s=this.elements,o=n[0],a=n[3],l=n[6],c=n[1],h=n[4],d=n[7],u=n[2],f=n[5],p=n[8],x=r[0],g=r[3],m=r[6],y=r[1],S=r[4],v=r[7],A=r[2],T=r[5],R=r[8];return s[0]=o*x+a*y+l*A,s[3]=o*g+a*S+l*T,s[6]=o*m+a*v+l*R,s[1]=c*x+h*y+d*A,s[4]=c*g+h*S+d*T,s[7]=c*m+h*v+d*R,s[2]=u*x+f*y+p*A,s[5]=u*g+f*S+p*T,s[8]=u*m+f*v+p*R,this}multiplyScalar(e){let t=this.elements;return t[0]*=e,t[3]*=e,t[6]*=e,t[1]*=e,t[4]*=e,t[7]*=e,t[2]*=e,t[5]*=e,t[8]*=e,this}determinant(){let e=this.elements,t=e[0],n=e[1],r=e[2],s=e[3],o=e[4],a=e[5],l=e[6],c=e[7],h=e[8];return t*o*h-t*a*c-n*s*h+n*a*l+r*s*c-r*o*l}invert(){let e=this.elements,t=e[0],n=e[1],r=e[2],s=e[3],o=e[4],a=e[5],l=e[6],c=e[7],h=e[8],d=h*o-a*c,u=a*l-h*s,f=c*s-o*l,p=t*d+n*u+r*f;if(p===0)return this.set(0,0,0,0,0,0,0,0,0);let x=1/p;return e[0]=d*x,e[1]=(r*c-h*n)*x,e[2]=(a*n-r*o)*x,e[3]=u*x,e[4]=(h*t-r*l)*x,e[5]=(r*s-a*t)*x,e[6]=f*x,e[7]=(n*l-c*t)*x,e[8]=(o*t-n*s)*x,this}transpose(){let e,t=this.elements;return e=t[1],t[1]=t[3],t[3]=e,e=t[2],t[2]=t[6],t[6]=e,e=t[5],t[5]=t[7],t[7]=e,this}getNormalMatrix(e){return this.setFromMatrix4(e).invert().transpose()}transposeIntoArray(e){let t=this.elements;return e[0]=t[0],e[1]=t[3],e[2]=t[6],e[3]=t[1],e[4]=t[4],e[5]=t[7],e[6]=t[2],e[7]=t[5],e[8]=t[8],this}setUvTransform(e,t,n,r,s,o,a){let l=Math.cos(s),c=Math.sin(s);return this.set(n*l,n*c,-n*(l*o+c*a)+o+e,-r*c,r*l,-r*(-c*o+l*a)+a+t,0,0,1),this}scale(e,t){return us("Matrix3: .scale() is deprecated. Use .makeScale() instead."),this.premultiply(Pu.makeScale(e,t)),this}rotate(e){return us("Matrix3: .rotate() is deprecated. Use .makeRotation() instead."),this.premultiply(Pu.makeRotation(-e)),this}translate(e,t){return us("Matrix3: .translate() is deprecated. Use .makeTranslation() instead."),this.premultiply(Pu.makeTranslation(e,t)),this}makeTranslation(e,t){return e.isVector2?this.set(1,0,e.x,0,1,e.y,0,0,1):this.set(1,0,e,0,1,t,0,0,1),this}makeRotation(e){let t=Math.cos(e),n=Math.sin(e);return this.set(t,-n,0,n,t,0,0,0,1),this}makeScale(e,t){return this.set(e,0,0,0,t,0,0,0,1),this}equals(e){let t=this.elements,n=e.elements;for(let r=0;r<9;r++)if(t[r]!==n[r])return!1;return!0}fromArray(e,t=0){for(let n=0;n<9;n++)this.elements[n]=e[n+t];return this}toArray(e=[],t=0){let n=this.elements;return e[t]=n[0],e[t+1]=n[1],e[t+2]=n[2],e[t+3]=n[3],e[t+4]=n[4],e[t+5]=n[5],e[t+6]=n[6],e[t+7]=n[7],e[t+8]=n[8],e}clone(){return new this.constructor().fromArray(this.elements)}},Pu=new ot,gp=new ot().set(.4123908,.3575843,.1804808,.212639,.7151687,.0721923,.0193308,.1191948,.9505322),xp=new ot().set(3.2409699,-1.5373832,-.4986108,-.9692436,1.8759675,.0415551,.0556301,-.203977,1.0569715);function py(){let i={enabled:!0,workingColorSpace:ea,spaces:{},convert:function(r,s,o){return this.enabled===!1||s===o||!s||!o||(this.spaces[s].transfer===Lt&&(r.r=ur(r.r),r.g=ur(r.g),r.b=ur(r.b)),this.spaces[s].primaries!==this.spaces[o].primaries&&(r.applyMatrix3(this.spaces[s].toXYZ),r.applyMatrix3(this.spaces[o].fromXYZ)),this.spaces[o].transfer===Lt&&(r.r=to(r.r),r.g=to(r.g),r.b=to(r.b))),r},workingToColorSpace:function(r,s){return this.convert(r,this.workingColorSpace,s)},colorSpaceToWorking:function(r,s){return this.convert(r,s,this.workingColorSpace)},getPrimaries:function(r){return this.spaces[r].primaries},getTransfer:function(r){return r===In?ta:this.spaces[r].transfer},getToneMappingMode:function(r){return this.spaces[r].outputColorSpaceConfig.toneMappingMode||"standard"},getLuminanceCoefficients:function(r,s=this.workingColorSpace){return r.fromArray(this.spaces[s].luminanceCoefficients)},define:function(r){Object.assign(this.spaces,r)},_getMatrix:function(r,s,o){return r.copy(this.spaces[s].toXYZ).multiply(this.spaces[o].fromXYZ)},_getDrawingBufferColorSpace:function(r){return this.spaces[r].outputColorSpaceConfig.drawingBufferColorSpace},_getUnpackColorSpace:function(r=this.workingColorSpace){return this.spaces[r].workingColorSpaceConfig.unpackColorSpace},fromWorkingColorSpace:function(r,s){return us("ColorManagement: .fromWorkingColorSpace() has been renamed to .workingToColorSpace()."),i.workingToColorSpace(r,s)},toWorkingColorSpace:function(r,s){return us("ColorManagement: .toWorkingColorSpace() has been renamed to .colorSpaceToWorking()."),i.colorSpaceToWorking(r,s)}},e=[.64,.33,.3,.6,.15,.06],t=[.2126,.7152,.0722],n=[.3127,.329];return i.define({[ea]:{primaries:e,whitePoint:n,transfer:ta,toXYZ:gp,fromXYZ:xp,luminanceCoefficients:t,workingColorSpaceConfig:{unpackColorSpace:Gt},outputColorSpaceConfig:{drawingBufferColorSpace:Gt}},[Gt]:{primaries:e,whitePoint:n,transfer:Lt,toXYZ:gp,fromXYZ:xp,luminanceCoefficients:t,outputColorSpaceConfig:{drawingBufferColorSpace:Gt}}}),i}var Mt=py();function ur(i){return i<.04045?i*.0773993808:Math.pow(i*.9478672986+.0521327014,2.4)}function to(i){return i<.0031308?i*12.92:1.055*Math.pow(i,.41666)-.055}var ks,$l=class{static getDataURL(e,t="image/png"){if(/^data:/i.test(e.src)||typeof HTMLCanvasElement>"u")return e.src;let n;if(e instanceof HTMLCanvasElement)n=e;else{ks===void 0&&(ks=na("canvas")),ks.width=e.width,ks.height=e.height;let r=ks.getContext("2d");e instanceof ImageData?r.putImageData(e,0,0):r.drawImage(e,0,0,e.width,e.height),n=ks}return n.toDataURL(t)}static sRGBToLinear(e){if(typeof HTMLImageElement<"u"&&e instanceof HTMLImageElement||typeof HTMLCanvasElement<"u"&&e instanceof HTMLCanvasElement||typeof ImageBitmap<"u"&&e instanceof ImageBitmap){let t=na("canvas");t.width=e.width,t.height=e.height;let n=t.getContext("2d");n.drawImage(e,0,0,e.width,e.height);let r=n.getImageData(0,0,e.width,e.height),s=r.data;for(let o=0;o<s.length;o++)s[o]=ur(s[o]/255)*255;return n.putImageData(r,0,0),t}else if(e.data){let t=e.data.slice(0);for(let n=0;n<t.length;n++)t instanceof Uint8Array||t instanceof Uint8ClampedArray?t[n]=Math.floor(ur(t[n]/255)*255):t[n]=ur(t[n]);return{data:t,width:e.width,height:e.height}}else return Xe("ImageUtils.sRGBToLinear(): Unsupported image type. No color space conversion applied."),e}},my=0,ro=class{constructor(e=null){this.isSource=!0,Object.defineProperty(this,"id",{value:my++}),this.uuid=Ms(),this.data=e,this.dataReady=!0,this.version=0}getSize(e){let t=this.data;return typeof HTMLVideoElement<"u"&&t instanceof HTMLVideoElement?e.set(t.videoWidth,t.videoHeight,0):typeof VideoFrame<"u"&&t instanceof VideoFrame?e.set(t.displayWidth,t.displayHeight,0):t!==null?e.set(t.width,t.height,t.depth||0):e.set(0,0,0),e}set needsUpdate(e){e===!0&&this.version++}toJSON(e){let t=e===void 0||typeof e=="string";if(!t&&e.images[this.uuid]!==void 0)return e.images[this.uuid];let n={uuid:this.uuid,url:""},r=this.data;if(r!==null){let s;if(Array.isArray(r)){s=[];for(let o=0,a=r.length;o<a;o++)r[o].isDataTexture?s.push(Lu(r[o].image)):s.push(Lu(r[o]))}else s=Lu(r);n.url=s}return t||(e.images[this.uuid]=n),n}};function Lu(i){return typeof HTMLImageElement<"u"&&i instanceof HTMLImageElement||typeof HTMLCanvasElement<"u"&&i instanceof HTMLCanvasElement||typeof ImageBitmap<"u"&&i instanceof ImageBitmap?$l.getDataURL(i):i.data?{data:Array.from(i.data),width:i.width,height:i.height,type:i.data.constructor.name}:(Xe("Texture: Unable to serialize Texture."),{})}var gy=0,Iu=new _,Tn=class i extends Ui{constructor(e=i.DEFAULT_IMAGE,t=i.DEFAULT_MAPPING,n=Ti,r=Ti,s=xn,o=er,a=Ci,l=Ln,c=i.DEFAULT_ANISOTROPY,h=In){super(),this.isTexture=!0,Object.defineProperty(this,"id",{value:gy++}),this.uuid=Ms(),this.name="",this.source=new ro(e),this.mipmaps=[],this.mapping=t,this.channel=0,this.wrapS=n,this.wrapT=r,this.magFilter=s,this.minFilter=o,this.anisotropy=c,this.format=a,this.internalFormat=null,this.type=l,this.offset=new Y(0,0),this.repeat=new Y(1,1),this.center=new Y(0,0),this.rotation=0,this.matrixAutoUpdate=!0,this.matrix=new ot,this.generateMipmaps=!0,this.premultiplyAlpha=!1,this.flipY=!0,this.unpackAlignment=4,this.colorSpace=h,this.userData={},this.updateRanges=[],this.version=0,this.onUpdate=null,this.renderTarget=null,this.isRenderTargetTexture=!1,this.isArrayTexture=!!(e&&e.depth&&e.depth>1),this.pmremVersion=0,this.normalized=!1}get width(){return this.source.getSize(Iu).x}get height(){return this.source.getSize(Iu).y}get depth(){return this.source.getSize(Iu).z}get image(){return this.source.data}set image(e){this.source.data=e}updateMatrix(){this.matrix.setUvTransform(this.offset.x,this.offset.y,this.repeat.x,this.repeat.y,this.rotation,this.center.x,this.center.y)}addUpdateRange(e,t){this.updateRanges.push({start:e,count:t})}clearUpdateRanges(){this.updateRanges.length=0}clone(){return new this.constructor().copy(this)}copy(e){return this.name=e.name,this.source=e.source,this.mipmaps=e.mipmaps.slice(0),this.mapping=e.mapping,this.channel=e.channel,this.wrapS=e.wrapS,this.wrapT=e.wrapT,this.magFilter=e.magFilter,this.minFilter=e.minFilter,this.anisotropy=e.anisotropy,this.format=e.format,this.internalFormat=e.internalFormat,this.type=e.type,this.normalized=e.normalized,this.offset.copy(e.offset),this.repeat.copy(e.repeat),this.center.copy(e.center),this.rotation=e.rotation,this.matrixAutoUpdate=e.matrixAutoUpdate,this.matrix.copy(e.matrix),this.generateMipmaps=e.generateMipmaps,this.premultiplyAlpha=e.premultiplyAlpha,this.flipY=e.flipY,this.unpackAlignment=e.unpackAlignment,this.colorSpace=e.colorSpace,this.renderTarget=e.renderTarget,this.isRenderTargetTexture=e.isRenderTargetTexture,this.isArrayTexture=e.isArrayTexture,this.userData=JSON.parse(JSON.stringify(e.userData)),this.needsUpdate=!0,this}setValues(e){for(let t in e){let n=e[t];if(n===void 0){Xe(`Texture.setValues(): parameter '${t}' has value of undefined.`);continue}let r=this[t];if(r===void 0){Xe(`Texture.setValues(): property '${t}' does not exist.`);continue}r&&n&&r.isVector2&&n.isVector2||r&&n&&r.isVector3&&n.isVector3||r&&n&&r.isMatrix3&&n.isMatrix3?r.copy(n):this[t]=n}}toJSON(e){let t=e===void 0||typeof e=="string";if(!t&&e.textures[this.uuid]!==void 0)return e.textures[this.uuid];let n={metadata:{version:4.7,type:"Texture",generator:"Texture.toJSON"},uuid:this.uuid,name:this.name,image:this.source.toJSON(e).uuid,mapping:this.mapping,channel:this.channel,repeat:[this.repeat.x,this.repeat.y],offset:[this.offset.x,this.offset.y],center:[this.center.x,this.center.y],rotation:this.rotation,wrap:[this.wrapS,this.wrapT],format:this.format,internalFormat:this.internalFormat,type:this.type,normalized:this.normalized,colorSpace:this.colorSpace,minFilter:this.minFilter,magFilter:this.magFilter,anisotropy:this.anisotropy,flipY:this.flipY,generateMipmaps:this.generateMipmaps,premultiplyAlpha:this.premultiplyAlpha,unpackAlignment:this.unpackAlignment};return Object.keys(this.userData).length>0&&(n.userData=this.userData),t||(e.textures[this.uuid]=n),n}dispose(){this.dispatchEvent({type:"dispose"})}transformUv(e){if(this.mapping!==wd)return e;if(e.applyMatrix3(this.matrix),e.x<0||e.x>1)switch(this.wrapS){case jl:e.x=e.x-Math.floor(e.x);break;case Ti:e.x=e.x<0?0:1;break;case Jl:Math.abs(Math.floor(e.x)%2)===1?e.x=Math.ceil(e.x)-e.x:e.x=e.x-Math.floor(e.x);break}if(e.y<0||e.y>1)switch(this.wrapT){case jl:e.y=e.y-Math.floor(e.y);break;case Ti:e.y=e.y<0?0:1;break;case Jl:Math.abs(Math.floor(e.y)%2)===1?e.y=Math.ceil(e.y)-e.y:e.y=e.y-Math.floor(e.y);break}return this.flipY&&(e.y=1-e.y),e}set needsUpdate(e){e===!0&&(this.version++,this.source.needsUpdate=!0)}set needsPMREMUpdate(e){e===!0&&this.pmremVersion++}};Tn.DEFAULT_IMAGE=null;Tn.DEFAULT_MAPPING=wd;Tn.DEFAULT_ANISOTROPY=1;var qe=class i{static{i.prototype.isVector4=!0}constructor(e=0,t=0,n=0,r=1){this.x=e,this.y=t,this.z=n,this.w=r}get width(){return this.z}set width(e){this.z=e}get height(){return this.w}set height(e){this.w=e}set(e,t,n,r){return this.x=e,this.y=t,this.z=n,this.w=r,this}setScalar(e){return this.x=e,this.y=e,this.z=e,this.w=e,this}setX(e){return this.x=e,this}setY(e){return this.y=e,this}setZ(e){return this.z=e,this}setW(e){return this.w=e,this}setComponent(e,t){switch(e){case 0:this.x=t;break;case 1:this.y=t;break;case 2:this.z=t;break;case 3:this.w=t;break;default:throw new Error("THREE.Vector4: index is out of range: "+e)}return this}getComponent(e){switch(e){case 0:return this.x;case 1:return this.y;case 2:return this.z;case 3:return this.w;default:throw new Error("THREE.Vector4: index is out of range: "+e)}}clone(){return new this.constructor(this.x,this.y,this.z,this.w)}copy(e){return this.x=e.x,this.y=e.y,this.z=e.z,this.w=e.w!==void 0?e.w:1,this}add(e){return this.x+=e.x,this.y+=e.y,this.z+=e.z,this.w+=e.w,this}addScalar(e){return this.x+=e,this.y+=e,this.z+=e,this.w+=e,this}addVectors(e,t){return this.x=e.x+t.x,this.y=e.y+t.y,this.z=e.z+t.z,this.w=e.w+t.w,this}addScaledVector(e,t){return this.x+=e.x*t,this.y+=e.y*t,this.z+=e.z*t,this.w+=e.w*t,this}sub(e){return this.x-=e.x,this.y-=e.y,this.z-=e.z,this.w-=e.w,this}subScalar(e){return this.x-=e,this.y-=e,this.z-=e,this.w-=e,this}subVectors(e,t){return this.x=e.x-t.x,this.y=e.y-t.y,this.z=e.z-t.z,this.w=e.w-t.w,this}multiply(e){return this.x*=e.x,this.y*=e.y,this.z*=e.z,this.w*=e.w,this}multiplyScalar(e){return this.x*=e,this.y*=e,this.z*=e,this.w*=e,this}applyMatrix4(e){let t=this.x,n=this.y,r=this.z,s=this.w,o=e.elements;return this.x=o[0]*t+o[4]*n+o[8]*r+o[12]*s,this.y=o[1]*t+o[5]*n+o[9]*r+o[13]*s,this.z=o[2]*t+o[6]*n+o[10]*r+o[14]*s,this.w=o[3]*t+o[7]*n+o[11]*r+o[15]*s,this}divide(e){return this.x/=e.x,this.y/=e.y,this.z/=e.z,this.w/=e.w,this}divideScalar(e){return this.multiplyScalar(1/e)}setAxisAngleFromQuaternion(e){this.w=2*Math.acos(e.w);let t=Math.sqrt(1-e.w*e.w);return t<1e-4?(this.x=1,this.y=0,this.z=0):(this.x=e.x/t,this.y=e.y/t,this.z=e.z/t),this}setAxisAngleFromRotationMatrix(e){let t,n,r,s,l=e.elements,c=l[0],h=l[4],d=l[8],u=l[1],f=l[5],p=l[9],x=l[2],g=l[6],m=l[10];if(Math.abs(h-u)<.01&&Math.abs(d-x)<.01&&Math.abs(p-g)<.01){if(Math.abs(h+u)<.1&&Math.abs(d+x)<.1&&Math.abs(p+g)<.1&&Math.abs(c+f+m-3)<.1)return this.set(1,0,0,0),this;t=Math.PI;let S=(c+1)/2,v=(f+1)/2,A=(m+1)/2,T=(h+u)/4,R=(d+x)/4,b=(p+g)/4;return S>v&&S>A?S<.01?(n=0,r=.707106781,s=.707106781):(n=Math.sqrt(S),r=T/n,s=R/n):v>A?v<.01?(n=.707106781,r=0,s=.707106781):(r=Math.sqrt(v),n=T/r,s=b/r):A<.01?(n=.707106781,r=.707106781,s=0):(s=Math.sqrt(A),n=R/s,r=b/s),this.set(n,r,s,t),this}let y=Math.sqrt((g-p)*(g-p)+(d-x)*(d-x)+(u-h)*(u-h));return Math.abs(y)<.001&&(y=1),this.x=(g-p)/y,this.y=(d-x)/y,this.z=(u-h)/y,this.w=Math.acos((c+f+m-1)/2),this}setFromMatrixPosition(e){let t=e.elements;return this.x=t[12],this.y=t[13],this.z=t[14],this.w=t[15],this}min(e){return this.x=Math.min(this.x,e.x),this.y=Math.min(this.y,e.y),this.z=Math.min(this.z,e.z),this.w=Math.min(this.w,e.w),this}max(e){return this.x=Math.max(this.x,e.x),this.y=Math.max(this.y,e.y),this.z=Math.max(this.z,e.z),this.w=Math.max(this.w,e.w),this}clamp(e,t){return this.x=vt(this.x,e.x,t.x),this.y=vt(this.y,e.y,t.y),this.z=vt(this.z,e.z,t.z),this.w=vt(this.w,e.w,t.w),this}clampScalar(e,t){return this.x=vt(this.x,e,t),this.y=vt(this.y,e,t),this.z=vt(this.z,e,t),this.w=vt(this.w,e,t),this}clampLength(e,t){let n=this.length();return this.divideScalar(n||1).multiplyScalar(vt(n,e,t))}floor(){return this.x=Math.floor(this.x),this.y=Math.floor(this.y),this.z=Math.floor(this.z),this.w=Math.floor(this.w),this}ceil(){return this.x=Math.ceil(this.x),this.y=Math.ceil(this.y),this.z=Math.ceil(this.z),this.w=Math.ceil(this.w),this}round(){return this.x=Math.round(this.x),this.y=Math.round(this.y),this.z=Math.round(this.z),this.w=Math.round(this.w),this}roundToZero(){return this.x=Math.trunc(this.x),this.y=Math.trunc(this.y),this.z=Math.trunc(this.z),this.w=Math.trunc(this.w),this}negate(){return this.x=-this.x,this.y=-this.y,this.z=-this.z,this.w=-this.w,this}dot(e){return this.x*e.x+this.y*e.y+this.z*e.z+this.w*e.w}lengthSq(){return this.x*this.x+this.y*this.y+this.z*this.z+this.w*this.w}length(){return Math.sqrt(this.x*this.x+this.y*this.y+this.z*this.z+this.w*this.w)}manhattanLength(){return Math.abs(this.x)+Math.abs(this.y)+Math.abs(this.z)+Math.abs(this.w)}normalize(){return this.divideScalar(this.length()||1)}setLength(e){return this.normalize().multiplyScalar(e)}lerp(e,t){return this.x+=(e.x-this.x)*t,this.y+=(e.y-this.y)*t,this.z+=(e.z-this.z)*t,this.w+=(e.w-this.w)*t,this}lerpVectors(e,t,n){return this.x=e.x+(t.x-e.x)*n,this.y=e.y+(t.y-e.y)*n,this.z=e.z+(t.z-e.z)*n,this.w=e.w+(t.w-e.w)*n,this}equals(e){return e.x===this.x&&e.y===this.y&&e.z===this.z&&e.w===this.w}fromArray(e,t=0){return this.x=e[t],this.y=e[t+1],this.z=e[t+2],this.w=e[t+3],this}toArray(e=[],t=0){return e[t]=this.x,e[t+1]=this.y,e[t+2]=this.z,e[t+3]=this.w,e}fromBufferAttribute(e,t){return this.x=e.getX(t),this.y=e.getY(t),this.z=e.getZ(t),this.w=e.getW(t),this}random(){return this.x=Math.random(),this.y=Math.random(),this.z=Math.random(),this.w=Math.random(),this}*[Symbol.iterator](){yield this.x,yield this.y,yield this.z,yield this.w}},ec=class extends Ui{constructor(e=1,t=1,n={}){super(),n=Object.assign({generateMipmaps:!1,internalFormat:null,minFilter:xn,depthBuffer:!0,stencilBuffer:!1,resolveDepthBuffer:!0,resolveStencilBuffer:!0,depthTexture:null,samples:0,count:1,depth:1,multiview:!1,useArrayDepthTexture:!1},n),this.isRenderTarget=!0,this.width=e,this.height=t,this.depth=n.depth,this.scissor=new qe(0,0,e,t),this.scissorTest=!1,this.viewport=new qe(0,0,e,t),this.textures=[];let r={width:e,height:t,depth:n.depth},s=new Tn(r),o=n.count;for(let a=0;a<o;a++)this.textures[a]=s.clone(),this.textures[a].isRenderTargetTexture=!0,this.textures[a].renderTarget=this;this._setTextureOptions(n),this.depthBuffer=n.depthBuffer,this.stencilBuffer=n.stencilBuffer,this.resolveDepthBuffer=n.resolveDepthBuffer,this.resolveStencilBuffer=n.resolveStencilBuffer,this._depthTexture=null,this.depthTexture=n.depthTexture,this.samples=n.samples,this.multiview=n.multiview,this.useArrayDepthTexture=n.useArrayDepthTexture}_setTextureOptions(e={}){let t={minFilter:xn,generateMipmaps:!1,flipY:!1,internalFormat:null};e.mapping!==void 0&&(t.mapping=e.mapping),e.wrapS!==void 0&&(t.wrapS=e.wrapS),e.wrapT!==void 0&&(t.wrapT=e.wrapT),e.wrapR!==void 0&&(t.wrapR=e.wrapR),e.magFilter!==void 0&&(t.magFilter=e.magFilter),e.minFilter!==void 0&&(t.minFilter=e.minFilter),e.format!==void 0&&(t.format=e.format),e.type!==void 0&&(t.type=e.type),e.anisotropy!==void 0&&(t.anisotropy=e.anisotropy),e.colorSpace!==void 0&&(t.colorSpace=e.colorSpace),e.flipY!==void 0&&(t.flipY=e.flipY),e.generateMipmaps!==void 0&&(t.generateMipmaps=e.generateMipmaps),e.internalFormat!==void 0&&(t.internalFormat=e.internalFormat);for(let n=0;n<this.textures.length;n++)this.textures[n].setValues(t)}get texture(){return this.textures[0]}set texture(e){this.textures[0]=e}set depthTexture(e){this._depthTexture!==null&&(this._depthTexture.renderTarget=null),e!==null&&(e.renderTarget=this),this._depthTexture=e}get depthTexture(){return this._depthTexture}setSize(e,t,n=1){if(this.width!==e||this.height!==t||this.depth!==n){this.width=e,this.height=t,this.depth=n;for(let r=0,s=this.textures.length;r<s;r++)this.textures[r].image.width=e,this.textures[r].image.height=t,this.textures[r].image.depth=n,this.textures[r].isData3DTexture!==!0&&(this.textures[r].isArrayTexture=this.textures[r].image.depth>1);this.dispose()}this.viewport.set(0,0,e,t),this.scissor.set(0,0,e,t)}clone(){return new this.constructor().copy(this)}copy(e){this.width=e.width,this.height=e.height,this.depth=e.depth,this.scissor.copy(e.scissor),this.scissorTest=e.scissorTest,this.viewport.copy(e.viewport),this.textures.length=0;for(let t=0,n=e.textures.length;t<n;t++){this.textures[t]=e.textures[t].clone(),this.textures[t].isRenderTargetTexture=!0,this.textures[t].renderTarget=this;let r=Object.assign({},e.textures[t].image);this.textures[t].source=new ro(r)}return this.depthBuffer=e.depthBuffer,this.stencilBuffer=e.stencilBuffer,this.resolveDepthBuffer=e.resolveDepthBuffer,this.resolveStencilBuffer=e.resolveStencilBuffer,e.depthTexture!==null&&(this.depthTexture=e.depthTexture.clone()),this.samples=e.samples,this.multiview=e.multiview,this.useArrayDepthTexture=e.useArrayDepthTexture,this}dispose(){this.dispatchEvent({type:"dispose"})}},Nt=class extends ec{constructor(e=1,t=1,n={}){super(e,t,n),this.isWebGLRenderTarget=!0}},ia=class extends Tn{constructor(e=null,t=1,n=1,r=1){super(null),this.isDataArrayTexture=!0,this.image={data:e,width:t,height:n,depth:r},this.magFilter=Zt,this.minFilter=Zt,this.wrapR=Ti,this.generateMipmaps=!1,this.flipY=!1,this.unpackAlignment=1,this.layerUpdates=new Set}addLayerUpdate(e){this.layerUpdates.add(e)}clearLayerUpdates(){this.layerUpdates.clear()}};var tc=class extends Tn{constructor(e=null,t=1,n=1,r=1){super(null),this.isData3DTexture=!0,this.image={data:e,width:t,height:n,depth:r},this.magFilter=Zt,this.minFilter=Zt,this.wrapR=Ti,this.generateMipmaps=!1,this.flipY=!1,this.unpackAlignment=1}};var Ve=class i{static{i.prototype.isMatrix4=!0}constructor(e,t,n,r,s,o,a,l,c,h,d,u,f,p,x,g){this.elements=[1,0,0,0,0,1,0,0,0,0,1,0,0,0,0,1],e!==void 0&&this.set(e,t,n,r,s,o,a,l,c,h,d,u,f,p,x,g)}set(e,t,n,r,s,o,a,l,c,h,d,u,f,p,x,g){let m=this.elements;return m[0]=e,m[4]=t,m[8]=n,m[12]=r,m[1]=s,m[5]=o,m[9]=a,m[13]=l,m[2]=c,m[6]=h,m[10]=d,m[14]=u,m[3]=f,m[7]=p,m[11]=x,m[15]=g,this}identity(){return this.set(1,0,0,0,0,1,0,0,0,0,1,0,0,0,0,1),this}clone(){return new i().fromArray(this.elements)}copy(e){let t=this.elements,n=e.elements;return t[0]=n[0],t[1]=n[1],t[2]=n[2],t[3]=n[3],t[4]=n[4],t[5]=n[5],t[6]=n[6],t[7]=n[7],t[8]=n[8],t[9]=n[9],t[10]=n[10],t[11]=n[11],t[12]=n[12],t[13]=n[13],t[14]=n[14],t[15]=n[15],this}copyPosition(e){let t=this.elements,n=e.elements;return t[12]=n[12],t[13]=n[13],t[14]=n[14],this}setFromMatrix3(e){let t=e.elements;return this.set(t[0],t[3],t[6],0,t[1],t[4],t[7],0,t[2],t[5],t[8],0,0,0,0,1),this}extractBasis(e,t,n){return this.determinantAffine()===0?(e.set(1,0,0),t.set(0,1,0),n.set(0,0,1),this):(e.setFromMatrixColumn(this,0),t.setFromMatrixColumn(this,1),n.setFromMatrixColumn(this,2),this)}makeBasis(e,t,n){return this.set(e.x,t.x,n.x,0,e.y,t.y,n.y,0,e.z,t.z,n.z,0,0,0,0,1),this}extractRotation(e){if(e.determinantAffine()===0)return this.identity();let t=this.elements,n=e.elements,r=1/Gs.setFromMatrixColumn(e,0).length(),s=1/Gs.setFromMatrixColumn(e,1).length(),o=1/Gs.setFromMatrixColumn(e,2).length();return t[0]=n[0]*r,t[1]=n[1]*r,t[2]=n[2]*r,t[3]=0,t[4]=n[4]*s,t[5]=n[5]*s,t[6]=n[6]*s,t[7]=0,t[8]=n[8]*o,t[9]=n[9]*o,t[10]=n[10]*o,t[11]=0,t[12]=0,t[13]=0,t[14]=0,t[15]=1,this}makeRotationFromEuler(e){let t=this.elements,n=e.x,r=e.y,s=e.z,o=Math.cos(n),a=Math.sin(n),l=Math.cos(r),c=Math.sin(r),h=Math.cos(s),d=Math.sin(s);if(e.order==="XYZ"){let u=o*h,f=o*d,p=a*h,x=a*d;t[0]=l*h,t[4]=-l*d,t[8]=c,t[1]=f+p*c,t[5]=u-x*c,t[9]=-a*l,t[2]=x-u*c,t[6]=p+f*c,t[10]=o*l}else if(e.order==="YXZ"){let u=l*h,f=l*d,p=c*h,x=c*d;t[0]=u+x*a,t[4]=p*a-f,t[8]=o*c,t[1]=o*d,t[5]=o*h,t[9]=-a,t[2]=f*a-p,t[6]=x+u*a,t[10]=o*l}else if(e.order==="ZXY"){let u=l*h,f=l*d,p=c*h,x=c*d;t[0]=u-x*a,t[4]=-o*d,t[8]=p+f*a,t[1]=f+p*a,t[5]=o*h,t[9]=x-u*a,t[2]=-o*c,t[6]=a,t[10]=o*l}else if(e.order==="ZYX"){let u=o*h,f=o*d,p=a*h,x=a*d;t[0]=l*h,t[4]=p*c-f,t[8]=u*c+x,t[1]=l*d,t[5]=x*c+u,t[9]=f*c-p,t[2]=-c,t[6]=a*l,t[10]=o*l}else if(e.order==="YZX"){let u=o*l,f=o*c,p=a*l,x=a*c;t[0]=l*h,t[4]=x-u*d,t[8]=p*d+f,t[1]=d,t[5]=o*h,t[9]=-a*h,t[2]=-c*h,t[6]=f*d+p,t[10]=u-x*d}else if(e.order==="XZY"){let u=o*l,f=o*c,p=a*l,x=a*c;t[0]=l*h,t[4]=-d,t[8]=c*h,t[1]=u*d+x,t[5]=o*h,t[9]=f*d-p,t[2]=p*d-f,t[6]=a*h,t[10]=x*d+u}return t[3]=0,t[7]=0,t[11]=0,t[12]=0,t[13]=0,t[14]=0,t[15]=1,this}makeRotationFromQuaternion(e){return this.compose(xy,e,vy)}lookAt(e,t,n){let r=this.elements;return ui.subVectors(e,t),ui.lengthSq()===0&&(ui.z=1),ui.normalize(),wr.crossVectors(n,ui),wr.lengthSq()===0&&(Math.abs(n.z)===1?ui.x+=1e-4:ui.z+=1e-4,ui.normalize(),wr.crossVectors(n,ui)),wr.normalize(),fl.crossVectors(ui,wr),r[0]=wr.x,r[4]=fl.x,r[8]=ui.x,r[1]=wr.y,r[5]=fl.y,r[9]=ui.y,r[2]=wr.z,r[6]=fl.z,r[10]=ui.z,this}multiply(e){return this.multiplyMatrices(this,e)}premultiply(e){return this.multiplyMatrices(e,this)}multiplyMatrices(e,t){let n=e.elements,r=t.elements,s=this.elements,o=n[0],a=n[4],l=n[8],c=n[12],h=n[1],d=n[5],u=n[9],f=n[13],p=n[2],x=n[6],g=n[10],m=n[14],y=n[3],S=n[7],v=n[11],A=n[15],T=r[0],R=r[4],b=r[8],w=r[12],P=r[1],L=r[5],O=r[9],D=r[13],U=r[2],F=r[6],G=r[10],k=r[14],ee=r[3],K=r[7],pe=r[11],ue=r[15];return s[0]=o*T+a*P+l*U+c*ee,s[4]=o*R+a*L+l*F+c*K,s[8]=o*b+a*O+l*G+c*pe,s[12]=o*w+a*D+l*k+c*ue,s[1]=h*T+d*P+u*U+f*ee,s[5]=h*R+d*L+u*F+f*K,s[9]=h*b+d*O+u*G+f*pe,s[13]=h*w+d*D+u*k+f*ue,s[2]=p*T+x*P+g*U+m*ee,s[6]=p*R+x*L+g*F+m*K,s[10]=p*b+x*O+g*G+m*pe,s[14]=p*w+x*D+g*k+m*ue,s[3]=y*T+S*P+v*U+A*ee,s[7]=y*R+S*L+v*F+A*K,s[11]=y*b+S*O+v*G+A*pe,s[15]=y*w+S*D+v*k+A*ue,this}multiplyScalar(e){let t=this.elements;return t[0]*=e,t[4]*=e,t[8]*=e,t[12]*=e,t[1]*=e,t[5]*=e,t[9]*=e,t[13]*=e,t[2]*=e,t[6]*=e,t[10]*=e,t[14]*=e,t[3]*=e,t[7]*=e,t[11]*=e,t[15]*=e,this}determinant(){let e=this.elements,t=e[0],n=e[4],r=e[8],s=e[12],o=e[1],a=e[5],l=e[9],c=e[13],h=e[2],d=e[6],u=e[10],f=e[14],p=e[3],x=e[7],g=e[11],m=e[15],y=l*f-c*u,S=a*f-c*d,v=a*u-l*d,A=o*f-c*h,T=o*u-l*h,R=o*d-a*h;return t*(x*y-g*S+m*v)-n*(p*y-g*A+m*T)+r*(p*S-x*A+m*R)-s*(p*v-x*T+g*R)}determinantAffine(){let e=this.elements,t=e[0],n=e[4],r=e[8],s=e[1],o=e[5],a=e[9],l=e[2],c=e[6],h=e[10];return t*(o*h-a*c)-n*(s*h-a*l)+r*(s*c-o*l)}transpose(){let e=this.elements,t;return t=e[1],e[1]=e[4],e[4]=t,t=e[2],e[2]=e[8],e[8]=t,t=e[6],e[6]=e[9],e[9]=t,t=e[3],e[3]=e[12],e[12]=t,t=e[7],e[7]=e[13],e[13]=t,t=e[11],e[11]=e[14],e[14]=t,this}setPosition(e,t,n){let r=this.elements;return e.isVector3?(r[12]=e.x,r[13]=e.y,r[14]=e.z):(r[12]=e,r[13]=t,r[14]=n),this}invert(){let e=this.elements,t=e[0],n=e[1],r=e[2],s=e[3],o=e[4],a=e[5],l=e[6],c=e[7],h=e[8],d=e[9],u=e[10],f=e[11],p=e[12],x=e[13],g=e[14],m=e[15],y=t*a-n*o,S=t*l-r*o,v=t*c-s*o,A=n*l-r*a,T=n*c-s*a,R=r*c-s*l,b=h*x-d*p,w=h*g-u*p,P=h*m-f*p,L=d*g-u*x,O=d*m-f*x,D=u*m-f*g,U=y*D-S*O+v*L+A*P-T*w+R*b;if(U===0)return this.set(0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0);let F=1/U;return e[0]=(a*D-l*O+c*L)*F,e[1]=(r*O-n*D-s*L)*F,e[2]=(x*R-g*T+m*A)*F,e[3]=(u*T-d*R-f*A)*F,e[4]=(l*P-o*D-c*w)*F,e[5]=(t*D-r*P+s*w)*F,e[6]=(g*v-p*R-m*S)*F,e[7]=(h*R-u*v+f*S)*F,e[8]=(o*O-a*P+c*b)*F,e[9]=(n*P-t*O-s*b)*F,e[10]=(p*T-x*v+m*y)*F,e[11]=(d*v-h*T-f*y)*F,e[12]=(a*w-o*L-l*b)*F,e[13]=(t*L-n*w+r*b)*F,e[14]=(x*S-p*A-g*y)*F,e[15]=(h*A-d*S+u*y)*F,this}scale(e){let t=this.elements,n=e.x,r=e.y,s=e.z;return t[0]*=n,t[4]*=r,t[8]*=s,t[1]*=n,t[5]*=r,t[9]*=s,t[2]*=n,t[6]*=r,t[10]*=s,t[3]*=n,t[7]*=r,t[11]*=s,this}getMaxScaleOnAxis(){let e=this.elements,t=e[0]*e[0]+e[1]*e[1]+e[2]*e[2],n=e[4]*e[4]+e[5]*e[5]+e[6]*e[6],r=e[8]*e[8]+e[9]*e[9]+e[10]*e[10];return Math.sqrt(Math.max(t,n,r))}makeTranslation(e,t,n){return e.isVector3?this.set(1,0,0,e.x,0,1,0,e.y,0,0,1,e.z,0,0,0,1):this.set(1,0,0,e,0,1,0,t,0,0,1,n,0,0,0,1),this}makeRotationX(e){let t=Math.cos(e),n=Math.sin(e);return this.set(1,0,0,0,0,t,-n,0,0,n,t,0,0,0,0,1),this}makeRotationY(e){let t=Math.cos(e),n=Math.sin(e);return this.set(t,0,n,0,0,1,0,0,-n,0,t,0,0,0,0,1),this}makeRotationZ(e){let t=Math.cos(e),n=Math.sin(e);return this.set(t,-n,0,0,n,t,0,0,0,0,1,0,0,0,0,1),this}makeRotationAxis(e,t){let n=Math.cos(t),r=Math.sin(t),s=1-n,o=e.x,a=e.y,l=e.z,c=s*o,h=s*a;return this.set(c*o+n,c*a-r*l,c*l+r*a,0,c*a+r*l,h*a+n,h*l-r*o,0,c*l-r*a,h*l+r*o,s*l*l+n,0,0,0,0,1),this}makeScale(e,t,n){return this.set(e,0,0,0,0,t,0,0,0,0,n,0,0,0,0,1),this}makeShear(e,t,n,r,s,o){return this.set(1,n,s,0,e,1,o,0,t,r,1,0,0,0,0,1),this}compose(e,t,n){let r=this.elements,s=t._x,o=t._y,a=t._z,l=t._w,c=s+s,h=o+o,d=a+a,u=s*c,f=s*h,p=s*d,x=o*h,g=o*d,m=a*d,y=l*c,S=l*h,v=l*d,A=n.x,T=n.y,R=n.z;return r[0]=(1-(x+m))*A,r[1]=(f+v)*A,r[2]=(p-S)*A,r[3]=0,r[4]=(f-v)*T,r[5]=(1-(u+m))*T,r[6]=(g+y)*T,r[7]=0,r[8]=(p+S)*R,r[9]=(g-y)*R,r[10]=(1-(u+x))*R,r[11]=0,r[12]=e.x,r[13]=e.y,r[14]=e.z,r[15]=1,this}decompose(e,t,n){let r=this.elements;e.x=r[12],e.y=r[13],e.z=r[14];let s=this.determinantAffine();if(s===0)return n.set(1,1,1),t.identity(),this;let o=Gs.set(r[0],r[1],r[2]).length(),a=Gs.set(r[4],r[5],r[6]).length(),l=Gs.set(r[8],r[9],r[10]).length();s<0&&(o=-o),Bi.copy(this);let c=1/o,h=1/a,d=1/l;return Bi.elements[0]*=c,Bi.elements[1]*=c,Bi.elements[2]*=c,Bi.elements[4]*=h,Bi.elements[5]*=h,Bi.elements[6]*=h,Bi.elements[8]*=d,Bi.elements[9]*=d,Bi.elements[10]*=d,t.setFromRotationMatrix(Bi),n.x=o,n.y=a,n.z=l,this}makePerspective(e,t,n,r,s,o,a=Oi,l=!1){let c=this.elements,h=2*s/(t-e),d=2*s/(n-r),u=(t+e)/(t-e),f=(n+r)/(n-r),p,x;if(l)p=s/(o-s),x=o*s/(o-s);else if(a===Oi)p=-(o+s)/(o-s),x=-2*o*s/(o-s);else if(a===no)p=-o/(o-s),x=-o*s/(o-s);else throw new Error("THREE.Matrix4.makePerspective(): Invalid coordinate system: "+a);return c[0]=h,c[4]=0,c[8]=u,c[12]=0,c[1]=0,c[5]=d,c[9]=f,c[13]=0,c[2]=0,c[6]=0,c[10]=p,c[14]=x,c[3]=0,c[7]=0,c[11]=-1,c[15]=0,this}makeOrthographic(e,t,n,r,s,o,a=Oi,l=!1){let c=this.elements,h=2/(t-e),d=2/(n-r),u=-(t+e)/(t-e),f=-(n+r)/(n-r),p,x;if(l)p=1/(o-s),x=o/(o-s);else if(a===Oi)p=-2/(o-s),x=-(o+s)/(o-s);else if(a===no)p=-1/(o-s),x=-s/(o-s);else throw new Error("THREE.Matrix4.makeOrthographic(): Invalid coordinate system: "+a);return c[0]=h,c[4]=0,c[8]=0,c[12]=u,c[1]=0,c[5]=d,c[9]=0,c[13]=f,c[2]=0,c[6]=0,c[10]=p,c[14]=x,c[3]=0,c[7]=0,c[11]=0,c[15]=1,this}equals(e){let t=this.elements,n=e.elements;for(let r=0;r<16;r++)if(t[r]!==n[r])return!1;return!0}fromArray(e,t=0){for(let n=0;n<16;n++)this.elements[n]=e[n+t];return this}toArray(e=[],t=0){let n=this.elements;return e[t]=n[0],e[t+1]=n[1],e[t+2]=n[2],e[t+3]=n[3],e[t+4]=n[4],e[t+5]=n[5],e[t+6]=n[6],e[t+7]=n[7],e[t+8]=n[8],e[t+9]=n[9],e[t+10]=n[10],e[t+11]=n[11],e[t+12]=n[12],e[t+13]=n[13],e[t+14]=n[14],e[t+15]=n[15],e}},Gs=new _,Bi=new Ve,xy=new _(0,0,0),vy=new _(1,1,1),wr=new _,fl=new _,ui=new _,vp=new Ve,yp=new Cn,Br=class i{constructor(e=0,t=0,n=0,r=i.DEFAULT_ORDER){this.isEuler=!0,this._x=e,this._y=t,this._z=n,this._order=r}get x(){return this._x}set x(e){this._x=e,this._onChangeCallback()}get y(){return this._y}set y(e){this._y=e,this._onChangeCallback()}get z(){return this._z}set z(e){this._z=e,this._onChangeCallback()}get order(){return this._order}set order(e){this._order=e,this._onChangeCallback()}set(e,t,n,r=this._order){return this._x=e,this._y=t,this._z=n,this._order=r,this._onChangeCallback(),this}clone(){return new this.constructor(this._x,this._y,this._z,this._order)}copy(e){return this._x=e._x,this._y=e._y,this._z=e._z,this._order=e._order,this._onChangeCallback(),this}setFromRotationMatrix(e,t=this._order,n=!0){let r=e.elements,s=r[0],o=r[4],a=r[8],l=r[1],c=r[5],h=r[9],d=r[2],u=r[6],f=r[10];switch(t){case"XYZ":this._y=Math.asin(vt(a,-1,1)),Math.abs(a)<.9999999?(this._x=Math.atan2(-h,f),this._z=Math.atan2(-o,s)):(this._x=Math.atan2(u,c),this._z=0);break;case"YXZ":this._x=Math.asin(-vt(h,-1,1)),Math.abs(h)<.9999999?(this._y=Math.atan2(a,f),this._z=Math.atan2(l,c)):(this._y=Math.atan2(-d,s),this._z=0);break;case"ZXY":this._x=Math.asin(vt(u,-1,1)),Math.abs(u)<.9999999?(this._y=Math.atan2(-d,f),this._z=Math.atan2(-o,c)):(this._y=0,this._z=Math.atan2(l,s));break;case"ZYX":this._y=Math.asin(-vt(d,-1,1)),Math.abs(d)<.9999999?(this._x=Math.atan2(u,f),this._z=Math.atan2(l,s)):(this._x=0,this._z=Math.atan2(-o,c));break;case"YZX":this._z=Math.asin(vt(l,-1,1)),Math.abs(l)<.9999999?(this._x=Math.atan2(-h,c),this._y=Math.atan2(-d,s)):(this._x=0,this._y=Math.atan2(a,f));break;case"XZY":this._z=Math.asin(-vt(o,-1,1)),Math.abs(o)<.9999999?(this._x=Math.atan2(u,c),this._y=Math.atan2(a,s)):(this._x=Math.atan2(-h,f),this._y=0);break;default:Xe("Euler: .setFromRotationMatrix() encountered an unknown order: "+t)}return this._order=t,n===!0&&this._onChangeCallback(),this}setFromQuaternion(e,t,n){return vp.makeRotationFromQuaternion(e),this.setFromRotationMatrix(vp,t,n)}setFromVector3(e,t=this._order){return this.set(e.x,e.y,e.z,t)}reorder(e){return yp.setFromEuler(this),this.setFromQuaternion(yp,e)}equals(e){return e._x===this._x&&e._y===this._y&&e._z===this._z&&e._order===this._order}fromArray(e){return this._x=e[0],this._y=e[1],this._z=e[2],e[3]!==void 0&&(this._order=e[3]),this._onChangeCallback(),this}toArray(e=[],t=0){return e[t]=this._x,e[t+1]=this._y,e[t+2]=this._z,e[t+3]=this._order,e}_onChange(e){return this._onChangeCallback=e,this}_onChangeCallback(){}*[Symbol.iterator](){yield this._x,yield this._y,yield this._z,yield this._order}};Br.DEFAULT_ORDER="XYZ";var ra=class{constructor(){this.mask=1}set(e){this.mask=(1<<e|0)>>>0}enable(e){this.mask|=1<<e|0}enableAll(){this.mask=-1}toggle(e){this.mask^=1<<e|0}disable(e){this.mask&=~(1<<e|0)}disableAll(){this.mask=0}test(e){return(this.mask&e.mask)!==0}isEnabled(e){return(this.mask&(1<<e|0))!==0}},yy=0,bp=new _,Vs=new Cn,or=new Ve,pl=new _,ko=new _,by=new _,My=new Cn,Mp=new _(1,0,0),Sp=new _(0,1,0),Ep=new _(0,0,1),_p={type:"added"},Sy={type:"removed"},Ws={type:"childadded",child:null},Du={type:"childremoved",child:null},fn=class i extends Ui{constructor(){super(),this.isObject3D=!0,Object.defineProperty(this,"id",{value:yy++}),this.uuid=Ms(),this.name="",this.type="Object3D",this.parent=null,this.children=[],this.up=i.DEFAULT_UP.clone();let e=new _,t=new Br,n=new Cn,r=new _(1,1,1);function s(){n.setFromEuler(t,!1)}function o(){t.setFromQuaternion(n,void 0,!1)}t._onChange(s),n._onChange(o),Object.defineProperties(this,{position:{configurable:!0,enumerable:!0,value:e},rotation:{configurable:!0,enumerable:!0,value:t},quaternion:{configurable:!0,enumerable:!0,value:n},scale:{configurable:!0,enumerable:!0,value:r},modelViewMatrix:{value:new Ve},normalMatrix:{value:new ot}}),this.matrix=new Ve,this.matrixWorld=new Ve,this.matrixAutoUpdate=i.DEFAULT_MATRIX_AUTO_UPDATE,this.matrixWorldAutoUpdate=i.DEFAULT_MATRIX_WORLD_AUTO_UPDATE,this.matrixWorldNeedsUpdate=!1,this.layers=new ra,this.visible=!0,this.castShadow=!1,this.receiveShadow=!1,this.frustumCulled=!0,this.renderOrder=0,this.animations=[],this.customDepthMaterial=void 0,this.customDistanceMaterial=void 0,this.static=!1,this.userData={},this.pivot=null}onBeforeShadow(){}onAfterShadow(){}onBeforeRender(){}onAfterRender(){}applyMatrix4(e){this.matrixAutoUpdate&&this.updateMatrix(),this.matrix.premultiply(e),this.matrix.decompose(this.position,this.quaternion,this.scale)}applyQuaternion(e){return this.quaternion.premultiply(e),this}setRotationFromAxisAngle(e,t){this.quaternion.setFromAxisAngle(e,t)}setRotationFromEuler(e){this.quaternion.setFromEuler(e,!0)}setRotationFromMatrix(e){this.quaternion.setFromRotationMatrix(e)}setRotationFromQuaternion(e){this.quaternion.copy(e)}rotateOnAxis(e,t){return Vs.setFromAxisAngle(e,t),this.quaternion.multiply(Vs),this}rotateOnWorldAxis(e,t){return Vs.setFromAxisAngle(e,t),this.quaternion.premultiply(Vs),this}rotateX(e){return this.rotateOnAxis(Mp,e)}rotateY(e){return this.rotateOnAxis(Sp,e)}rotateZ(e){return this.rotateOnAxis(Ep,e)}translateOnAxis(e,t){return bp.copy(e).applyQuaternion(this.quaternion),this.position.add(bp.multiplyScalar(t)),this}translateX(e){return this.translateOnAxis(Mp,e)}translateY(e){return this.translateOnAxis(Sp,e)}translateZ(e){return this.translateOnAxis(Ep,e)}localToWorld(e){return this.updateWorldMatrix(!0,!1),e.applyMatrix4(this.matrixWorld)}worldToLocal(e){return this.updateWorldMatrix(!0,!1),e.applyMatrix4(or.copy(this.matrixWorld).invert())}lookAt(e,t,n){e.isVector3?pl.copy(e):pl.set(e,t,n);let r=this.parent;this.updateWorldMatrix(!0,!1),ko.setFromMatrixPosition(this.matrixWorld),this.isCamera||this.isLight?or.lookAt(ko,pl,this.up):or.lookAt(pl,ko,this.up),this.quaternion.setFromRotationMatrix(or),r&&(or.extractRotation(r.matrixWorld),Vs.setFromRotationMatrix(or),this.quaternion.premultiply(Vs.invert()))}add(e){if(arguments.length>1){for(let t=0;t<arguments.length;t++)this.add(arguments[t]);return this}return e===this?(et("Object3D.add: object can't be added as a child of itself.",e),this):(e&&e.isObject3D?(e.removeFromParent(),e.parent=this,this.children.push(e),e.dispatchEvent(_p),Ws.child=e,this.dispatchEvent(Ws),Ws.child=null):et("Object3D.add: object not an instance of THREE.Object3D.",e),this)}remove(e){if(arguments.length>1){for(let n=0;n<arguments.length;n++)this.remove(arguments[n]);return this}let t=this.children.indexOf(e);return t!==-1&&(e.parent=null,this.children.splice(t,1),e.dispatchEvent(Sy),Du.child=e,this.dispatchEvent(Du),Du.child=null),this}removeFromParent(){let e=this.parent;return e!==null&&e.remove(this),this}clear(){return this.remove(...this.children)}attach(e){return this.updateWorldMatrix(!0,!1),or.copy(this.matrixWorld).invert(),e.parent!==null&&(e.parent.updateWorldMatrix(!0,!1),or.multiply(e.parent.matrixWorld)),e.applyMatrix4(or),e.removeFromParent(),e.parent=this,this.children.push(e),e.updateWorldMatrix(!1,!0),e.dispatchEvent(_p),Ws.child=e,this.dispatchEvent(Ws),Ws.child=null,this}getObjectById(e){return this.getObjectByProperty("id",e)}getObjectByName(e){return this.getObjectByProperty("name",e)}getObjectByProperty(e,t){if(this[e]===t)return this;for(let n=0,r=this.children.length;n<r;n++){let o=this.children[n].getObjectByProperty(e,t);if(o!==void 0)return o}}getObjectsByProperty(e,t,n=[]){this[e]===t&&n.push(this);let r=this.children;for(let s=0,o=r.length;s<o;s++)r[s].getObjectsByProperty(e,t,n);return n}getWorldPosition(e){return this.updateWorldMatrix(!0,!1),e.setFromMatrixPosition(this.matrixWorld)}getWorldQuaternion(e){return this.updateWorldMatrix(!0,!1),this.matrixWorld.decompose(ko,e,by),e}getWorldScale(e){return this.updateWorldMatrix(!0,!1),this.matrixWorld.decompose(ko,My,e),e}getWorldDirection(e){this.updateWorldMatrix(!0,!1);let t=this.matrixWorld.elements;return e.set(t[8],t[9],t[10]).normalize()}raycast(){}traverse(e){e(this);let t=this.children;for(let n=0,r=t.length;n<r;n++)t[n].traverse(e)}traverseVisible(e){if(this.visible===!1)return;e(this);let t=this.children;for(let n=0,r=t.length;n<r;n++)t[n].traverseVisible(e)}traverseAncestors(e){let t=this.parent;t!==null&&(e(t),t.traverseAncestors(e))}updateMatrix(){this.matrix.compose(this.position,this.quaternion,this.scale);let e=this.pivot;if(e!==null){let t=e.x,n=e.y,r=e.z,s=this.matrix.elements;s[12]+=t-s[0]*t-s[4]*n-s[8]*r,s[13]+=n-s[1]*t-s[5]*n-s[9]*r,s[14]+=r-s[2]*t-s[6]*n-s[10]*r}this.matrixWorldNeedsUpdate=!0}updateMatrixWorld(e){this.matrixAutoUpdate&&this.updateMatrix(),(this.matrixWorldNeedsUpdate||e)&&(this.matrixWorldAutoUpdate===!0&&(this.parent===null?this.matrixWorld.copy(this.matrix):this.matrixWorld.multiplyMatrices(this.parent.matrixWorld,this.matrix)),this.matrixWorldNeedsUpdate=!1,e=!0);let t=this.children;for(let n=0,r=t.length;n<r;n++)t[n].updateMatrixWorld(e)}updateWorldMatrix(e,t,n=!1){let r=this.parent;if(e===!0&&r!==null&&r.updateWorldMatrix(!0,!1),this.matrixAutoUpdate&&this.updateMatrix(),(this.matrixWorldNeedsUpdate||n)&&(this.matrixWorldAutoUpdate===!0&&(this.parent===null?this.matrixWorld.copy(this.matrix):this.matrixWorld.multiplyMatrices(this.parent.matrixWorld,this.matrix)),this.matrixWorldNeedsUpdate=!1,n=!0),t===!0){let s=this.children;for(let o=0,a=s.length;o<a;o++)s[o].updateWorldMatrix(!1,!0,n)}}toJSON(e){let t=e===void 0||typeof e=="string",n={};t&&(e={geometries:{},materials:{},textures:{},images:{},shapes:{},skeletons:{},animations:{},nodes:{}},n.metadata={version:4.7,type:"Object",generator:"Object3D.toJSON"});let r={};r.uuid=this.uuid,r.type=this.type,this.name!==""&&(r.name=this.name),this.castShadow===!0&&(r.castShadow=!0),this.receiveShadow===!0&&(r.receiveShadow=!0),this.visible===!1&&(r.visible=!1),this.frustumCulled===!1&&(r.frustumCulled=!1),this.renderOrder!==0&&(r.renderOrder=this.renderOrder),this.static!==!1&&(r.static=this.static),Object.keys(this.userData).length>0&&(r.userData=this.userData),r.layers=this.layers.mask,r.matrix=this.matrix.toArray(),r.up=this.up.toArray(),this.pivot!==null&&(r.pivot=this.pivot.toArray()),this.matrixAutoUpdate===!1&&(r.matrixAutoUpdate=!1),this.morphTargetDictionary!==void 0&&(r.morphTargetDictionary=Object.assign({},this.morphTargetDictionary)),this.morphTargetInfluences!==void 0&&(r.morphTargetInfluences=this.morphTargetInfluences.slice()),this.isInstancedMesh&&(r.type="InstancedMesh",r.count=this.count,r.instanceMatrix=this.instanceMatrix.toJSON(),this.instanceColor!==null&&(r.instanceColor=this.instanceColor.toJSON())),this.isBatchedMesh&&(r.type="BatchedMesh",r.perObjectFrustumCulled=this.perObjectFrustumCulled,r.sortObjects=this.sortObjects,r.drawRanges=this._drawRanges,r.reservedRanges=this._reservedRanges,r.geometryInfo=this._geometryInfo.map(a=>({...a,boundingBox:a.boundingBox?a.boundingBox.toJSON():void 0,boundingSphere:a.boundingSphere?a.boundingSphere.toJSON():void 0})),r.instanceInfo=this._instanceInfo.map(a=>({...a})),r.availableInstanceIds=this._availableInstanceIds.slice(),r.availableGeometryIds=this._availableGeometryIds.slice(),r.nextIndexStart=this._nextIndexStart,r.nextVertexStart=this._nextVertexStart,r.geometryCount=this._geometryCount,r.maxInstanceCount=this._maxInstanceCount,r.maxVertexCount=this._maxVertexCount,r.maxIndexCount=this._maxIndexCount,r.geometryInitialized=this._geometryInitialized,r.matricesTexture=this._matricesTexture.toJSON(e),r.indirectTexture=this._indirectTexture.toJSON(e),this._colorsTexture!==null&&(r.colorsTexture=this._colorsTexture.toJSON(e)),this.boundingSphere!==null&&(r.boundingSphere=this.boundingSphere.toJSON()),this.boundingBox!==null&&(r.boundingBox=this.boundingBox.toJSON()));function s(a,l){return a[l.uuid]===void 0&&(a[l.uuid]=l.toJSON(e)),l.uuid}if(this.isScene)this.background&&(this.background.isColor?r.background=this.background.toJSON():this.background.isTexture&&(r.background=this.background.toJSON(e).uuid)),this.environment&&this.environment.isTexture&&this.environment.isRenderTargetTexture!==!0&&(r.environment=this.environment.toJSON(e).uuid);else if(this.isMesh||this.isLine||this.isPoints){r.geometry=s(e.geometries,this.geometry);let a=this.geometry.parameters;if(a!==void 0&&a.shapes!==void 0){let l=a.shapes;if(Array.isArray(l))for(let c=0,h=l.length;c<h;c++){let d=l[c];s(e.shapes,d)}else s(e.shapes,l)}}if(this.isSkinnedMesh&&(r.bindMode=this.bindMode,r.bindMatrix=this.bindMatrix.toArray(),this.skeleton!==void 0&&(s(e.skeletons,this.skeleton),r.skeleton=this.skeleton.uuid)),this.material!==void 0)if(Array.isArray(this.material)){let a=[];for(let l=0,c=this.material.length;l<c;l++)a.push(s(e.materials,this.material[l]));r.material=a}else r.material=s(e.materials,this.material);if(this.children.length>0){r.children=[];for(let a=0;a<this.children.length;a++)r.children.push(this.children[a].toJSON(e).object)}if(this.animations.length>0){r.animations=[];for(let a=0;a<this.animations.length;a++){let l=this.animations[a];r.animations.push(s(e.animations,l))}}if(t){let a=o(e.geometries),l=o(e.materials),c=o(e.textures),h=o(e.images),d=o(e.shapes),u=o(e.skeletons),f=o(e.animations),p=o(e.nodes);a.length>0&&(n.geometries=a),l.length>0&&(n.materials=l),c.length>0&&(n.textures=c),h.length>0&&(n.images=h),d.length>0&&(n.shapes=d),u.length>0&&(n.skeletons=u),f.length>0&&(n.animations=f),p.length>0&&(n.nodes=p)}return n.object=r,n;function o(a){let l=[];for(let c in a){let h=a[c];delete h.metadata,l.push(h)}return l}}clone(e){return new this.constructor().copy(this,e)}copy(e,t=!0){if(this.name=e.name,this.up.copy(e.up),this.position.copy(e.position),this.rotation.order=e.rotation.order,this.quaternion.copy(e.quaternion),this.scale.copy(e.scale),this.pivot=e.pivot!==null?e.pivot.clone():null,this.matrix.copy(e.matrix),this.matrixWorld.copy(e.matrixWorld),this.matrixAutoUpdate=e.matrixAutoUpdate,this.matrixWorldAutoUpdate=e.matrixWorldAutoUpdate,this.matrixWorldNeedsUpdate=e.matrixWorldNeedsUpdate,this.layers.mask=e.layers.mask,this.visible=e.visible,this.castShadow=e.castShadow,this.receiveShadow=e.receiveShadow,this.frustumCulled=e.frustumCulled,this.renderOrder=e.renderOrder,this.static=e.static,this.animations=e.animations.slice(),this.userData=JSON.parse(JSON.stringify(e.userData)),t===!0)for(let n=0;n<e.children.length;n++){let r=e.children[n];this.add(r.clone())}return this}};fn.DEFAULT_UP=new _(0,1,0);fn.DEFAULT_MATRIX_AUTO_UPDATE=!0;fn.DEFAULT_MATRIX_WORLD_AUTO_UPDATE=!0;var nt=class extends fn{constructor(){super(),this.isGroup=!0,this.type="Group"}},Ey={type:"move"},so=class{constructor(){this._targetRay=null,this._grip=null,this._hand=null}getHandSpace(){return this._hand===null&&(this._hand=new nt,this._hand.matrixAutoUpdate=!1,this._hand.visible=!1,this._hand.joints={},this._hand.inputState={pinching:!1}),this._hand}getTargetRaySpace(){return this._targetRay===null&&(this._targetRay=new nt,this._targetRay.matrixAutoUpdate=!1,this._targetRay.visible=!1,this._targetRay.hasLinearVelocity=!1,this._targetRay.linearVelocity=new _,this._targetRay.hasAngularVelocity=!1,this._targetRay.angularVelocity=new _),this._targetRay}getGripSpace(){return this._grip===null&&(this._grip=new nt,this._grip.matrixAutoUpdate=!1,this._grip.visible=!1,this._grip.hasLinearVelocity=!1,this._grip.linearVelocity=new _,this._grip.hasAngularVelocity=!1,this._grip.angularVelocity=new _,this._grip.eventsEnabled=!1),this._grip}dispatchEvent(e){return this._targetRay!==null&&this._targetRay.dispatchEvent(e),this._grip!==null&&this._grip.dispatchEvent(e),this._hand!==null&&this._hand.dispatchEvent(e),this}connect(e){if(e&&e.hand){let t=this._hand;if(t)for(let n of e.hand.values())this._getHandJoint(t,n)}return this.dispatchEvent({type:"connected",data:e}),this}disconnect(e){return this.dispatchEvent({type:"disconnected",data:e}),this._targetRay!==null&&(this._targetRay.visible=!1),this._grip!==null&&(this._grip.visible=!1),this._hand!==null&&(this._hand.visible=!1),this}update(e,t,n){let r=null,s=null,o=null,a=this._targetRay,l=this._grip,c=this._hand;if(e&&t.session.visibilityState!=="visible-blurred"){if(c&&e.hand){o=!0;for(let x of e.hand.values()){let g=t.getJointPose(x,n),m=this._getHandJoint(c,x);g!==null&&(m.matrix.fromArray(g.transform.matrix),m.matrix.decompose(m.position,m.rotation,m.scale),m.matrixWorldNeedsUpdate=!0,m.jointRadius=g.radius),m.visible=g!==null}let h=c.joints["index-finger-tip"],d=c.joints["thumb-tip"],u=h.position.distanceTo(d.position),f=.02,p=.005;c.inputState.pinching&&u>f+p?(c.inputState.pinching=!1,this.dispatchEvent({type:"pinchend",handedness:e.handedness,target:this})):!c.inputState.pinching&&u<=f-p&&(c.inputState.pinching=!0,this.dispatchEvent({type:"pinchstart",handedness:e.handedness,target:this}))}else l!==null&&e.gripSpace&&(s=t.getPose(e.gripSpace,n),s!==null&&(l.matrix.fromArray(s.transform.matrix),l.matrix.decompose(l.position,l.rotation,l.scale),l.matrixWorldNeedsUpdate=!0,s.linearVelocity?(l.hasLinearVelocity=!0,l.linearVelocity.copy(s.linearVelocity)):l.hasLinearVelocity=!1,s.angularVelocity?(l.hasAngularVelocity=!0,l.angularVelocity.copy(s.angularVelocity)):l.hasAngularVelocity=!1,l.eventsEnabled&&l.dispatchEvent({type:"gripUpdated",data:e,target:this})));a!==null&&(r=t.getPose(e.targetRaySpace,n),r===null&&s!==null&&(r=s),r!==null&&(a.matrix.fromArray(r.transform.matrix),a.matrix.decompose(a.position,a.rotation,a.scale),a.matrixWorldNeedsUpdate=!0,r.linearVelocity?(a.hasLinearVelocity=!0,a.linearVelocity.copy(r.linearVelocity)):a.hasLinearVelocity=!1,r.angularVelocity?(a.hasAngularVelocity=!0,a.angularVelocity.copy(r.angularVelocity)):a.hasAngularVelocity=!1,this.dispatchEvent(Ey)))}return a!==null&&(a.visible=r!==null),l!==null&&(l.visible=s!==null),c!==null&&(c.visible=o!==null),this}_getHandJoint(e,t){if(e.joints[t.jointName]===void 0){let n=new nt;n.matrixAutoUpdate=!1,n.visible=!1,e.joints[t.jointName]=n,e.add(n)}return e.joints[t.jointName]}},Pm={aliceblue:15792383,antiquewhite:16444375,aqua:65535,aquamarine:8388564,azure:15794175,beige:16119260,bisque:16770244,black:0,blanchedalmond:16772045,blue:255,blueviolet:9055202,brown:10824234,burlywood:14596231,cadetblue:6266528,chartreuse:8388352,chocolate:13789470,coral:16744272,cornflowerblue:6591981,cornsilk:16775388,crimson:14423100,cyan:65535,darkblue:139,darkcyan:35723,darkgoldenrod:12092939,darkgray:11119017,darkgreen:25600,darkgrey:11119017,darkkhaki:12433259,darkmagenta:9109643,darkolivegreen:5597999,darkorange:16747520,darkorchid:10040012,darkred:9109504,darksalmon:15308410,darkseagreen:9419919,darkslateblue:4734347,darkslategray:3100495,darkslategrey:3100495,darkturquoise:52945,darkviolet:9699539,deeppink:16716947,deepskyblue:49151,dimgray:6908265,dimgrey:6908265,dodgerblue:2003199,firebrick:11674146,floralwhite:16775920,forestgreen:2263842,fuchsia:16711935,gainsboro:14474460,ghostwhite:16316671,gold:16766720,goldenrod:14329120,gray:8421504,green:32768,greenyellow:11403055,grey:8421504,honeydew:15794160,hotpink:16738740,indianred:13458524,indigo:4915330,ivory:16777200,khaki:15787660,lavender:15132410,lavenderblush:16773365,lawngreen:8190976,lemonchiffon:16775885,lightblue:11393254,lightcoral:15761536,lightcyan:14745599,lightgoldenrodyellow:16448210,lightgray:13882323,lightgreen:9498256,lightgrey:13882323,lightpink:16758465,lightsalmon:16752762,lightseagreen:2142890,lightskyblue:8900346,lightslategray:7833753,lightslategrey:7833753,lightsteelblue:11584734,lightyellow:16777184,lime:65280,limegreen:3329330,linen:16445670,magenta:16711935,maroon:8388608,mediumaquamarine:6737322,mediumblue:205,mediumorchid:12211667,mediumpurple:9662683,mediumseagreen:3978097,mediumslateblue:8087790,mediumspringgreen:64154,mediumturquoise:4772300,mediumvioletred:13047173,midnightblue:1644912,mintcream:16121850,mistyrose:16770273,moccasin:16770229,navajowhite:16768685,navy:128,oldlace:16643558,olive:8421376,olivedrab:7048739,orange:16753920,orangered:16729344,orchid:14315734,palegoldenrod:15657130,palegreen:10025880,paleturquoise:11529966,palevioletred:14381203,papayawhip:16773077,peachpuff:16767673,peru:13468991,pink:16761035,plum:14524637,powderblue:11591910,purple:8388736,rebeccapurple:6697881,red:16711680,rosybrown:12357519,royalblue:4286945,saddlebrown:9127187,salmon:16416882,sandybrown:16032864,seagreen:3050327,seashell:16774638,sienna:10506797,silver:12632256,skyblue:8900331,slateblue:6970061,slategray:7372944,slategrey:7372944,snow:16775930,springgreen:65407,steelblue:4620980,tan:13808780,teal:32896,thistle:14204888,tomato:16737095,turquoise:4251856,violet:15631086,wheat:16113331,white:16777215,whitesmoke:16119285,yellow:16776960,yellowgreen:10145074},Ar={h:0,s:0,l:0},ml={h:0,s:0,l:0};function Bu(i,e,t){return t<0&&(t+=1),t>1&&(t-=1),t<1/6?i+(e-i)*6*t:t<1/2?e:t<2/3?i+(e-i)*6*(2/3-t):i}var re=class{constructor(e,t,n){return this.isColor=!0,this.r=1,this.g=1,this.b=1,this.set(e,t,n)}set(e,t,n){if(t===void 0&&n===void 0){let r=e;r&&r.isColor?this.copy(r):typeof r=="number"?this.setHex(r):typeof r=="string"&&this.setStyle(r)}else this.setRGB(e,t,n);return this}setScalar(e){return this.r=e,this.g=e,this.b=e,this}setHex(e,t=Gt){return e=Math.floor(e),this.r=(e>>16&255)/255,this.g=(e>>8&255)/255,this.b=(e&255)/255,Mt.colorSpaceToWorking(this,t),this}setRGB(e,t,n,r=Mt.workingColorSpace){return this.r=e,this.g=t,this.b=n,Mt.colorSpaceToWorking(this,r),this}setHSL(e,t,n,r=Mt.workingColorSpace){if(e=Fd(e,1),t=vt(t,0,1),n=vt(n,0,1),t===0)this.r=this.g=this.b=n;else{let s=n<=.5?n*(1+t):n+t-n*t,o=2*n-s;this.r=Bu(o,s,e+1/3),this.g=Bu(o,s,e),this.b=Bu(o,s,e-1/3)}return Mt.colorSpaceToWorking(this,r),this}setStyle(e,t=Gt){function n(s){s!==void 0&&parseFloat(s)<1&&Xe("Color: Alpha component of "+e+" will be ignored.")}let r;if(r=/^(\w+)\(([^\)]*)\)/.exec(e)){let s,o=r[1],a=r[2];switch(o){case"rgb":case"rgba":if(s=/^\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)\s*(?:,\s*(\d*\.?\d+)\s*)?$/.exec(a))return n(s[4]),this.setRGB(Math.min(255,parseInt(s[1],10))/255,Math.min(255,parseInt(s[2],10))/255,Math.min(255,parseInt(s[3],10))/255,t);if(s=/^\s*(\d+)\%\s*,\s*(\d+)\%\s*,\s*(\d+)\%\s*(?:,\s*(\d*\.?\d+)\s*)?$/.exec(a))return n(s[4]),this.setRGB(Math.min(100,parseInt(s[1],10))/100,Math.min(100,parseInt(s[2],10))/100,Math.min(100,parseInt(s[3],10))/100,t);break;case"hsl":case"hsla":if(s=/^\s*(\d*\.?\d+)\s*,\s*(\d*\.?\d+)\%\s*,\s*(\d*\.?\d+)\%\s*(?:,\s*(\d*\.?\d+)\s*)?$/.exec(a))return n(s[4]),this.setHSL(parseFloat(s[1])/360,parseFloat(s[2])/100,parseFloat(s[3])/100,t);break;default:Xe("Color: Unknown color model "+e)}}else if(r=/^\#([A-Fa-f\d]+)$/.exec(e)){let s=r[1],o=s.length;if(o===3)return this.setRGB(parseInt(s.charAt(0),16)/15,parseInt(s.charAt(1),16)/15,parseInt(s.charAt(2),16)/15,t);if(o===6)return this.setHex(parseInt(s,16),t);Xe("Color: Invalid hex color "+e)}else if(e&&e.length>0)return this.setColorName(e,t);return this}setColorName(e,t=Gt){let n=Pm[e.toLowerCase()];return n!==void 0?this.setHex(n,t):Xe("Color: Unknown color "+e),this}clone(){return new this.constructor(this.r,this.g,this.b)}copy(e){return this.r=e.r,this.g=e.g,this.b=e.b,this}copySRGBToLinear(e){return this.r=ur(e.r),this.g=ur(e.g),this.b=ur(e.b),this}copyLinearToSRGB(e){return this.r=to(e.r),this.g=to(e.g),this.b=to(e.b),this}convertSRGBToLinear(){return this.copySRGBToLinear(this),this}convertLinearToSRGB(){return this.copyLinearToSRGB(this),this}getHex(e=Gt){return Mt.workingToColorSpace(Un.copy(this),e),Math.round(vt(Un.r*255,0,255))*65536+Math.round(vt(Un.g*255,0,255))*256+Math.round(vt(Un.b*255,0,255))}getHexString(e=Gt){return("000000"+this.getHex(e).toString(16)).slice(-6)}getHSL(e,t=Mt.workingColorSpace){Mt.workingToColorSpace(Un.copy(this),t);let n=Un.r,r=Un.g,s=Un.b,o=Math.max(n,r,s),a=Math.min(n,r,s),l,c,h=(a+o)/2;if(a===o)l=0,c=0;else{let d=o-a;switch(c=h<=.5?d/(o+a):d/(2-o-a),o){case n:l=(r-s)/d+(r<s?6:0);break;case r:l=(s-n)/d+2;break;case s:l=(n-r)/d+4;break}l/=6}return e.h=l,e.s=c,e.l=h,e}getRGB(e,t=Mt.workingColorSpace){return Mt.workingToColorSpace(Un.copy(this),t),e.r=Un.r,e.g=Un.g,e.b=Un.b,e}getStyle(e=Gt){Mt.workingToColorSpace(Un.copy(this),e);let t=Un.r,n=Un.g,r=Un.b;return e!==Gt?`color(${e} ${t.toFixed(3)} ${n.toFixed(3)} ${r.toFixed(3)})`:`rgb(${Math.round(t*255)},${Math.round(n*255)},${Math.round(r*255)})`}offsetHSL(e,t,n){return this.getHSL(Ar),this.setHSL(Ar.h+e,Ar.s+t,Ar.l+n)}add(e){return this.r+=e.r,this.g+=e.g,this.b+=e.b,this}addColors(e,t){return this.r=e.r+t.r,this.g=e.g+t.g,this.b=e.b+t.b,this}addScalar(e){return this.r+=e,this.g+=e,this.b+=e,this}sub(e){return this.r=Math.max(0,this.r-e.r),this.g=Math.max(0,this.g-e.g),this.b=Math.max(0,this.b-e.b),this}multiply(e){return this.r*=e.r,this.g*=e.g,this.b*=e.b,this}multiplyScalar(e){return this.r*=e,this.g*=e,this.b*=e,this}lerp(e,t){return this.r+=(e.r-this.r)*t,this.g+=(e.g-this.g)*t,this.b+=(e.b-this.b)*t,this}lerpColors(e,t,n){return this.r=e.r+(t.r-e.r)*n,this.g=e.g+(t.g-e.g)*n,this.b=e.b+(t.b-e.b)*n,this}lerpHSL(e,t){this.getHSL(Ar),e.getHSL(ml);let n=jo(Ar.h,ml.h,t),r=jo(Ar.s,ml.s,t),s=jo(Ar.l,ml.l,t);return this.setHSL(n,r,s),this}setFromVector3(e){return this.r=e.x,this.g=e.y,this.b=e.z,this}applyMatrix3(e){let t=this.r,n=this.g,r=this.b,s=e.elements;return this.r=s[0]*t+s[3]*n+s[6]*r,this.g=s[1]*t+s[4]*n+s[7]*r,this.b=s[2]*t+s[5]*n+s[8]*r,this}equals(e){return e.r===this.r&&e.g===this.g&&e.b===this.b}fromArray(e,t=0){return this.r=e[t],this.g=e[t+1],this.b=e[t+2],this}toArray(e=[],t=0){return e[t]=this.r,e[t+1]=this.g,e[t+2]=this.b,e}fromBufferAttribute(e,t){return this.r=e.getX(t),this.g=e.getY(t),this.b=e.getZ(t),this}toJSON(){return this.getHex()}*[Symbol.iterator](){yield this.r,yield this.g,yield this.b}},Un=new re;re.NAMES=Pm;var ps=class extends fn{constructor(){super(),this.isScene=!0,this.type="Scene",this.background=null,this.environment=null,this.fog=null,this.backgroundBlurriness=0,this.backgroundIntensity=1,this.backgroundRotation=new Br,this.environmentIntensity=1,this.environmentRotation=new Br,this.overrideMaterial=null,typeof __THREE_DEVTOOLS__<"u"&&__THREE_DEVTOOLS__.dispatchEvent(new CustomEvent("observe",{detail:this}))}copy(e,t){return super.copy(e,t),e.background!==null&&(this.background=e.background.clone()),e.environment!==null&&(this.environment=e.environment.clone()),e.fog!==null&&(this.fog=e.fog.clone()),this.backgroundBlurriness=e.backgroundBlurriness,this.backgroundIntensity=e.backgroundIntensity,this.backgroundRotation.copy(e.backgroundRotation),this.environmentIntensity=e.environmentIntensity,this.environmentRotation.copy(e.environmentRotation),e.overrideMaterial!==null&&(this.overrideMaterial=e.overrideMaterial.clone()),this.matrixAutoUpdate=e.matrixAutoUpdate,this}toJSON(e){let t=super.toJSON(e);return this.fog!==null&&(t.object.fog=this.fog.toJSON()),this.backgroundBlurriness>0&&(t.object.backgroundBlurriness=this.backgroundBlurriness),this.backgroundIntensity!==1&&(t.object.backgroundIntensity=this.backgroundIntensity),t.object.backgroundRotation=this.backgroundRotation.toArray(),this.environmentIntensity!==1&&(t.object.environmentIntensity=this.environmentIntensity),t.object.environmentRotation=this.environmentRotation.toArray(),t}},Fi=new _,ar=new _,Fu=new _,lr=new _,Xs=new _,Ys=new _,Tp=new _,Nu=new _,Ou=new _,Uu=new _,Hu=new qe,zu=new qe,ku=new qe,Ir=class i{constructor(e=new _,t=new _,n=new _){this.a=e,this.b=t,this.c=n}static getNormal(e,t,n,r){r.subVectors(n,t),Fi.subVectors(e,t),r.cross(Fi);let s=r.lengthSq();return s>0?r.multiplyScalar(1/Math.sqrt(s)):r.set(0,0,0)}static getBarycoord(e,t,n,r,s){Fi.subVectors(r,t),ar.subVectors(n,t),Fu.subVectors(e,t);let o=Fi.dot(Fi),a=Fi.dot(ar),l=Fi.dot(Fu),c=ar.dot(ar),h=ar.dot(Fu),d=o*c-a*a;if(d===0)return s.set(0,0,0),null;let u=1/d,f=(c*l-a*h)*u,p=(o*h-a*l)*u;return s.set(1-f-p,p,f)}static containsPoint(e,t,n,r){return this.getBarycoord(e,t,n,r,lr)===null?!1:lr.x>=0&&lr.y>=0&&lr.x+lr.y<=1}static getInterpolation(e,t,n,r,s,o,a,l){return this.getBarycoord(e,t,n,r,lr)===null?(l.x=0,l.y=0,"z"in l&&(l.z=0),"w"in l&&(l.w=0),null):(l.setScalar(0),l.addScaledVector(s,lr.x),l.addScaledVector(o,lr.y),l.addScaledVector(a,lr.z),l)}static getInterpolatedAttribute(e,t,n,r,s,o){return Hu.setScalar(0),zu.setScalar(0),ku.setScalar(0),Hu.fromBufferAttribute(e,t),zu.fromBufferAttribute(e,n),ku.fromBufferAttribute(e,r),o.setScalar(0),o.addScaledVector(Hu,s.x),o.addScaledVector(zu,s.y),o.addScaledVector(ku,s.z),o}static isFrontFacing(e,t,n,r){return Fi.subVectors(n,t),ar.subVectors(e,t),Fi.cross(ar).dot(r)<0}set(e,t,n){return this.a.copy(e),this.b.copy(t),this.c.copy(n),this}setFromPointsAndIndices(e,t,n,r){return this.a.copy(e[t]),this.b.copy(e[n]),this.c.copy(e[r]),this}setFromAttributeAndIndices(e,t,n,r){return this.a.fromBufferAttribute(e,t),this.b.fromBufferAttribute(e,n),this.c.fromBufferAttribute(e,r),this}clone(){return new this.constructor().copy(this)}copy(e){return this.a.copy(e.a),this.b.copy(e.b),this.c.copy(e.c),this}getArea(){return Fi.subVectors(this.c,this.b),ar.subVectors(this.a,this.b),Fi.cross(ar).length()*.5}getMidpoint(e){return e.addVectors(this.a,this.b).add(this.c).multiplyScalar(1/3)}getNormal(e){return i.getNormal(this.a,this.b,this.c,e)}getPlane(e){return e.setFromCoplanarPoints(this.a,this.b,this.c)}getBarycoord(e,t){return i.getBarycoord(e,this.a,this.b,this.c,t)}getInterpolation(e,t,n,r,s){return i.getInterpolation(e,this.a,this.b,this.c,t,n,r,s)}containsPoint(e){return i.containsPoint(e,this.a,this.b,this.c)}isFrontFacing(e){return i.isFrontFacing(this.a,this.b,this.c,e)}intersectsBox(e){return e.intersectsTriangle(this)}closestPointToPoint(e,t){let n=this.a,r=this.b,s=this.c,o,a;Xs.subVectors(r,n),Ys.subVectors(s,n),Nu.subVectors(e,n);let l=Xs.dot(Nu),c=Ys.dot(Nu);if(l<=0&&c<=0)return t.copy(n);Ou.subVectors(e,r);let h=Xs.dot(Ou),d=Ys.dot(Ou);if(h>=0&&d<=h)return t.copy(r);let u=l*d-h*c;if(u<=0&&l>=0&&h<=0)return o=l/(l-h),t.copy(n).addScaledVector(Xs,o);Uu.subVectors(e,s);let f=Xs.dot(Uu),p=Ys.dot(Uu);if(p>=0&&f<=p)return t.copy(s);let x=f*c-l*p;if(x<=0&&c>=0&&p<=0)return a=c/(c-p),t.copy(n).addScaledVector(Ys,a);let g=h*p-f*d;if(g<=0&&d-h>=0&&f-p>=0)return Tp.subVectors(s,r),a=(d-h)/(d-h+(f-p)),t.copy(r).addScaledVector(Tp,a);let m=1/(g+x+u);return o=x*m,a=u*m,t.copy(n).addScaledVector(Xs,o).addScaledVector(Ys,a)}equals(e){return e.a.equals(this.a)&&e.b.equals(this.b)&&e.c.equals(this.c)}},pn=class{constructor(e=new _(1/0,1/0,1/0),t=new _(-1/0,-1/0,-1/0)){this.isBox3=!0,this.min=e,this.max=t}set(e,t){return this.min.copy(e),this.max.copy(t),this}setFromArray(e){this.makeEmpty();for(let t=0,n=e.length;t<n;t+=3)this.expandByPoint(Ni.fromArray(e,t));return this}setFromBufferAttribute(e){this.makeEmpty();for(let t=0,n=e.count;t<n;t++)this.expandByPoint(Ni.fromBufferAttribute(e,t));return this}setFromPoints(e){this.makeEmpty();for(let t=0,n=e.length;t<n;t++)this.expandByPoint(e[t]);return this}setFromCenterAndSize(e,t){let n=Ni.copy(t).multiplyScalar(.5);return this.min.copy(e).sub(n),this.max.copy(e).add(n),this}setFromObject(e,t=!1){return this.makeEmpty(),this.expandByObject(e,t)}clone(){return new this.constructor().copy(this)}copy(e){return this.min.copy(e.min),this.max.copy(e.max),this}makeEmpty(){return this.min.x=this.min.y=this.min.z=1/0,this.max.x=this.max.y=this.max.z=-1/0,this}isEmpty(){return this.max.x<this.min.x||this.max.y<this.min.y||this.max.z<this.min.z}getCenter(e){return this.isEmpty()?e.set(0,0,0):e.addVectors(this.min,this.max).multiplyScalar(.5)}getSize(e){return this.isEmpty()?e.set(0,0,0):e.subVectors(this.max,this.min)}expandByPoint(e){return this.min.min(e),this.max.max(e),this}expandByVector(e){return this.min.sub(e),this.max.add(e),this}expandByScalar(e){return this.min.addScalar(-e),this.max.addScalar(e),this}expandByObject(e,t=!1){e.updateWorldMatrix(!1,!1);let n=e.geometry;if(n!==void 0){let s=n.getAttribute("position");if(t===!0&&s!==void 0&&e.isInstancedMesh!==!0)for(let o=0,a=s.count;o<a;o++)e.isMesh===!0?e.getVertexPosition(o,Ni):Ni.fromBufferAttribute(s,o),Ni.applyMatrix4(e.matrixWorld),this.expandByPoint(Ni);else e.boundingBox!==void 0?(e.boundingBox===null&&e.computeBoundingBox(),gl.copy(e.boundingBox)):(n.boundingBox===null&&n.computeBoundingBox(),gl.copy(n.boundingBox)),gl.applyMatrix4(e.matrixWorld),this.union(gl)}let r=e.children;for(let s=0,o=r.length;s<o;s++)this.expandByObject(r[s],t);return this}containsPoint(e){return e.x>=this.min.x&&e.x<=this.max.x&&e.y>=this.min.y&&e.y<=this.max.y&&e.z>=this.min.z&&e.z<=this.max.z}containsBox(e){return this.min.x<=e.min.x&&e.max.x<=this.max.x&&this.min.y<=e.min.y&&e.max.y<=this.max.y&&this.min.z<=e.min.z&&e.max.z<=this.max.z}getParameter(e,t){return t.set((e.x-this.min.x)/(this.max.x-this.min.x),(e.y-this.min.y)/(this.max.y-this.min.y),(e.z-this.min.z)/(this.max.z-this.min.z))}intersectsBox(e){return e.max.x>=this.min.x&&e.min.x<=this.max.x&&e.max.y>=this.min.y&&e.min.y<=this.max.y&&e.max.z>=this.min.z&&e.min.z<=this.max.z}intersectsSphere(e){return this.clampPoint(e.center,Ni),Ni.distanceToSquared(e.center)<=e.radius*e.radius}intersectsPlane(e){let t,n;return e.normal.x>0?(t=e.normal.x*this.min.x,n=e.normal.x*this.max.x):(t=e.normal.x*this.max.x,n=e.normal.x*this.min.x),e.normal.y>0?(t+=e.normal.y*this.min.y,n+=e.normal.y*this.max.y):(t+=e.normal.y*this.max.y,n+=e.normal.y*this.min.y),e.normal.z>0?(t+=e.normal.z*this.min.z,n+=e.normal.z*this.max.z):(t+=e.normal.z*this.max.z,n+=e.normal.z*this.min.z),t<=-e.constant&&n>=-e.constant}intersectsTriangle(e){if(this.isEmpty())return!1;this.getCenter(Go),xl.subVectors(this.max,Go),Ks.subVectors(e.a,Go),qs.subVectors(e.b,Go),Zs.subVectors(e.c,Go),Rr.subVectors(qs,Ks),Cr.subVectors(Zs,qs),os.subVectors(Ks,Zs);let t=[0,-Rr.z,Rr.y,0,-Cr.z,Cr.y,0,-os.z,os.y,Rr.z,0,-Rr.x,Cr.z,0,-Cr.x,os.z,0,-os.x,-Rr.y,Rr.x,0,-Cr.y,Cr.x,0,-os.y,os.x,0];return!Gu(t,Ks,qs,Zs,xl)||(t=[1,0,0,0,1,0,0,0,1],!Gu(t,Ks,qs,Zs,xl))?!1:(vl.crossVectors(Rr,Cr),t=[vl.x,vl.y,vl.z],Gu(t,Ks,qs,Zs,xl))}clampPoint(e,t){return t.copy(e).clamp(this.min,this.max)}distanceToPoint(e){return this.clampPoint(e,Ni).distanceTo(e)}getBoundingSphere(e){return this.isEmpty()?e.makeEmpty():(this.getCenter(e.center),e.radius=this.getSize(Ni).length()*.5),e}intersect(e){return this.min.max(e.min),this.max.min(e.max),this.isEmpty()&&this.makeEmpty(),this}union(e){return this.min.min(e.min),this.max.max(e.max),this}applyMatrix4(e){return this.isEmpty()?this:(cr[0].set(this.min.x,this.min.y,this.min.z).applyMatrix4(e),cr[1].set(this.min.x,this.min.y,this.max.z).applyMatrix4(e),cr[2].set(this.min.x,this.max.y,this.min.z).applyMatrix4(e),cr[3].set(this.min.x,this.max.y,this.max.z).applyMatrix4(e),cr[4].set(this.max.x,this.min.y,this.min.z).applyMatrix4(e),cr[5].set(this.max.x,this.min.y,this.max.z).applyMatrix4(e),cr[6].set(this.max.x,this.max.y,this.min.z).applyMatrix4(e),cr[7].set(this.max.x,this.max.y,this.max.z).applyMatrix4(e),this.setFromPoints(cr),this)}translate(e){return this.min.add(e),this.max.add(e),this}equals(e){return e.min.equals(this.min)&&e.max.equals(this.max)}toJSON(){return{min:this.min.toArray(),max:this.max.toArray()}}fromJSON(e){return this.min.fromArray(e.min),this.max.fromArray(e.max),this}},cr=[new _,new _,new _,new _,new _,new _,new _,new _],Ni=new _,gl=new pn,Ks=new _,qs=new _,Zs=new _,Rr=new _,Cr=new _,os=new _,Go=new _,xl=new _,vl=new _,as=new _;function Gu(i,e,t,n,r){for(let s=0,o=i.length-3;s<=o;s+=3){as.fromArray(i,s);let a=r.x*Math.abs(as.x)+r.y*Math.abs(as.y)+r.z*Math.abs(as.z),l=e.dot(as),c=t.dot(as),h=n.dot(as);if(Math.max(-Math.max(l,c,h),Math.min(l,c,h))>a)return!1}return!0}var dn=new _,yl=new Y,_y=0,nn=class extends Ui{constructor(e,t,n=!1){if(super(),Array.isArray(e))throw new TypeError("THREE.BufferAttribute: array should be a Typed Array.");this.isBufferAttribute=!0,Object.defineProperty(this,"id",{value:_y++}),this.name="",this.array=e,this.itemSize=t,this.count=e!==void 0?e.length/t:0,this.normalized=n,this.usage=od,this.updateRanges=[],this.gpuType=Ri,this.version=0}onUploadCallback(){}set needsUpdate(e){e===!0&&this.version++}setUsage(e){return this.usage=e,this}addUpdateRange(e,t){this.updateRanges.push({start:e,count:t})}clearUpdateRanges(){this.updateRanges.length=0}copy(e){return this.name=e.name,this.array=new e.array.constructor(e.array),this.itemSize=e.itemSize,this.count=e.count,this.normalized=e.normalized,this.usage=e.usage,this.gpuType=e.gpuType,this}copyAt(e,t,n){e*=this.itemSize,n*=t.itemSize;for(let r=0,s=this.itemSize;r<s;r++)this.array[e+r]=t.array[n+r];return this}copyArray(e){return this.array.set(e),this}applyMatrix3(e){if(this.itemSize===2)for(let t=0,n=this.count;t<n;t++)yl.fromBufferAttribute(this,t),yl.applyMatrix3(e),this.setXY(t,yl.x,yl.y);else if(this.itemSize===3)for(let t=0,n=this.count;t<n;t++)dn.fromBufferAttribute(this,t),dn.applyMatrix3(e),this.setXYZ(t,dn.x,dn.y,dn.z);return this}applyMatrix4(e){for(let t=0,n=this.count;t<n;t++)dn.fromBufferAttribute(this,t),dn.applyMatrix4(e),this.setXYZ(t,dn.x,dn.y,dn.z);return this}applyNormalMatrix(e){for(let t=0,n=this.count;t<n;t++)dn.fromBufferAttribute(this,t),dn.applyNormalMatrix(e),this.setXYZ(t,dn.x,dn.y,dn.z);return this}transformDirection(e){for(let t=0,n=this.count;t<n;t++)dn.fromBufferAttribute(this,t),dn.transformDirection(e),this.setXYZ(t,dn.x,dn.y,dn.z);return this}set(e,t=0){return this.array.set(e,t),this}getComponent(e,t){let n=this.array[e*this.itemSize+t];return this.normalized&&(n=eo(n,this.array)),n}setComponent(e,t,n){return this.normalized&&(n=qn(n,this.array)),this.array[e*this.itemSize+t]=n,this}getX(e){let t=this.array[e*this.itemSize];return this.normalized&&(t=eo(t,this.array)),t}setX(e,t){return this.normalized&&(t=qn(t,this.array)),this.array[e*this.itemSize]=t,this}getY(e){let t=this.array[e*this.itemSize+1];return this.normalized&&(t=eo(t,this.array)),t}setY(e,t){return this.normalized&&(t=qn(t,this.array)),this.array[e*this.itemSize+1]=t,this}getZ(e){let t=this.array[e*this.itemSize+2];return this.normalized&&(t=eo(t,this.array)),t}setZ(e,t){return this.normalized&&(t=qn(t,this.array)),this.array[e*this.itemSize+2]=t,this}getW(e){let t=this.array[e*this.itemSize+3];return this.normalized&&(t=eo(t,this.array)),t}setW(e,t){return this.normalized&&(t=qn(t,this.array)),this.array[e*this.itemSize+3]=t,this}setXY(e,t,n){return e*=this.itemSize,this.normalized&&(t=qn(t,this.array),n=qn(n,this.array)),this.array[e+0]=t,this.array[e+1]=n,this}setXYZ(e,t,n,r){return e*=this.itemSize,this.normalized&&(t=qn(t,this.array),n=qn(n,this.array),r=qn(r,this.array)),this.array[e+0]=t,this.array[e+1]=n,this.array[e+2]=r,this}setXYZW(e,t,n,r,s){return e*=this.itemSize,this.normalized&&(t=qn(t,this.array),n=qn(n,this.array),r=qn(r,this.array),s=qn(s,this.array)),this.array[e+0]=t,this.array[e+1]=n,this.array[e+2]=r,this.array[e+3]=s,this}onUpload(e){return this.onUploadCallback=e,this}clone(){return new this.constructor(this.array,this.itemSize).copy(this)}toJSON(){let e={itemSize:this.itemSize,type:this.array.constructor.name,array:Array.from(this.array),normalized:this.normalized};return this.name!==""&&(e.name=this.name),this.usage!==od&&(e.usage=this.usage),e}dispose(){this.dispatchEvent({type:"dispose"})}};var sa=class extends nn{constructor(e,t,n){super(new Uint16Array(e),t,n)}};var oa=class extends nn{constructor(e,t,n){super(new Uint32Array(e),t,n)}};var tt=class extends nn{constructor(e,t,n){super(new Float32Array(e),t,n)}},Ty=new pn,Vo=new _,Vu=new _,wi=class{constructor(e=new _,t=-1){this.isSphere=!0,this.center=e,this.radius=t}set(e,t){return this.center.copy(e),this.radius=t,this}setFromPoints(e,t){let n=this.center;t!==void 0?n.copy(t):Ty.setFromPoints(e).getCenter(n);let r=0;for(let s=0,o=e.length;s<o;s++)r=Math.max(r,n.distanceToSquared(e[s]));return this.radius=Math.sqrt(r),this}copy(e){return this.center.copy(e.center),this.radius=e.radius,this}isEmpty(){return this.radius<0}makeEmpty(){return this.center.set(0,0,0),this.radius=-1,this}containsPoint(e){return e.distanceToSquared(this.center)<=this.radius*this.radius}distanceToPoint(e){return e.distanceTo(this.center)-this.radius}intersectsSphere(e){let t=this.radius+e.radius;return e.center.distanceToSquared(this.center)<=t*t}intersectsBox(e){return e.intersectsSphere(this)}intersectsPlane(e){return Math.abs(e.distanceToPoint(this.center))<=this.radius}clampPoint(e,t){let n=this.center.distanceToSquared(e);return t.copy(e),n>this.radius*this.radius&&(t.sub(this.center).normalize(),t.multiplyScalar(this.radius).add(this.center)),t}getBoundingBox(e){return this.isEmpty()?(e.makeEmpty(),e):(e.set(this.center,this.center),e.expandByScalar(this.radius),e)}applyMatrix4(e){return this.center.applyMatrix4(e),this.radius=this.radius*e.getMaxScaleOnAxis(),this}translate(e){return this.center.add(e),this}expandByPoint(e){if(this.isEmpty())return this.center.copy(e),this.radius=0,this;Vo.subVectors(e,this.center);let t=Vo.lengthSq();if(t>this.radius*this.radius){let n=Math.sqrt(t),r=(n-this.radius)*.5;this.center.addScaledVector(Vo,r/n),this.radius+=r}return this}union(e){return e.isEmpty()?this:this.isEmpty()?(this.copy(e),this):(this.center.equals(e.center)===!0?this.radius=Math.max(this.radius,e.radius):(Vu.subVectors(e.center,this.center).setLength(e.radius),this.expandByPoint(Vo.copy(e.center).add(Vu)),this.expandByPoint(Vo.copy(e.center).sub(Vu))),this)}equals(e){return e.center.equals(this.center)&&e.radius===this.radius}clone(){return new this.constructor().copy(this)}toJSON(){return{radius:this.radius,center:this.center.toArray()}}fromJSON(e){return this.radius=e.radius,this.center.fromArray(e.center),this}},wy=0,_i=new Ve,Wu=new fn,js=new _,di=new pn,Wo=new pn,_n=new _,Dt=class i extends Ui{constructor(){super(),this.isBufferGeometry=!0,Object.defineProperty(this,"id",{value:wy++}),this.uuid=Ms(),this.name="",this.type="BufferGeometry",this.index=null,this.indirect=null,this.indirectOffset=0,this.attributes={},this.morphAttributes={},this.morphTargetsRelative=!1,this.groups=[],this.boundingBox=null,this.boundingSphere=null,this.drawRange={start:0,count:1/0},this.userData={},this._transformed=!1}getIndex(){return this.index}setIndex(e){return Array.isArray(e)?this.index=new(jv(e)?oa:sa)(e,1):this.index=e,this}setIndirect(e,t=0){return this.indirect=e,this.indirectOffset=t,this}getIndirect(){return this.indirect}getAttribute(e){return this.attributes[e]}setAttribute(e,t){return this.attributes[e]=t,this}deleteAttribute(e){return delete this.attributes[e],this}hasAttribute(e){return this.attributes[e]!==void 0}addGroup(e,t,n=0){this.groups.push({start:e,count:t,materialIndex:n})}clearGroups(){this.groups=[]}setDrawRange(e,t){this.drawRange.start=e,this.drawRange.count=t}applyMatrix4(e){let t=this.attributes.position;t!==void 0&&(t.applyMatrix4(e),t.needsUpdate=!0);let n=this.attributes.normal;if(n!==void 0){let s=new ot().getNormalMatrix(e);n.applyNormalMatrix(s),n.needsUpdate=!0}let r=this.attributes.tangent;return r!==void 0&&(r.transformDirection(e),r.needsUpdate=!0),this.boundingBox!==null&&this.computeBoundingBox(),this.boundingSphere!==null&&this.computeBoundingSphere(),this._transformed=!0,this}applyQuaternion(e){return _i.makeRotationFromQuaternion(e),this.applyMatrix4(_i),this}rotateX(e){return _i.makeRotationX(e),this.applyMatrix4(_i),this}rotateY(e){return _i.makeRotationY(e),this.applyMatrix4(_i),this}rotateZ(e){return _i.makeRotationZ(e),this.applyMatrix4(_i),this}translate(e,t,n){return _i.makeTranslation(e,t,n),this.applyMatrix4(_i),this}scale(e,t,n){return _i.makeScale(e,t,n),this.applyMatrix4(_i),this}lookAt(e){return Wu.lookAt(e),Wu.updateMatrix(),this.applyMatrix4(Wu.matrix),this}center(){return this.computeBoundingBox(),this.boundingBox.getCenter(js).negate(),this.translate(js.x,js.y,js.z),this}setFromPoints(e){let t=this.getAttribute("position");if(t===void 0){let n=[];for(let r=0,s=e.length;r<s;r++){let o=e[r];n.push(o.x,o.y,o.z||0)}this.setAttribute("position",new tt(n,3))}else{let n=Math.min(e.length,t.count);for(let r=0;r<n;r++){let s=e[r];t.setXYZ(r,s.x,s.y,s.z||0)}e.length>t.count&&Xe("BufferGeometry: Buffer size too small for points data. Use .dispose() and create a new geometry."),t.needsUpdate=!0}return this}computeBoundingBox(){this.boundingBox===null&&(this.boundingBox=new pn);let e=this.attributes.position,t=this.morphAttributes.position;if(e&&e.isGLBufferAttribute){et("BufferGeometry.computeBoundingBox(): GLBufferAttribute requires a manual bounding box.",this),this.boundingBox.set(new _(-1/0,-1/0,-1/0),new _(1/0,1/0,1/0));return}if(e!==void 0){if(this.boundingBox.setFromBufferAttribute(e),t)for(let n=0,r=t.length;n<r;n++){let s=t[n];di.setFromBufferAttribute(s),this.morphTargetsRelative?(_n.addVectors(this.boundingBox.min,di.min),this.boundingBox.expandByPoint(_n),_n.addVectors(this.boundingBox.max,di.max),this.boundingBox.expandByPoint(_n)):(this.boundingBox.expandByPoint(di.min),this.boundingBox.expandByPoint(di.max))}}else this.boundingBox.makeEmpty();(isNaN(this.boundingBox.min.x)||isNaN(this.boundingBox.min.y)||isNaN(this.boundingBox.min.z))&&et('BufferGeometry.computeBoundingBox(): Computed min/max have NaN values. The "position" attribute is likely to have NaN values.',this)}computeBoundingSphere(){this.boundingSphere===null&&(this.boundingSphere=new wi);let e=this.attributes.position,t=this.morphAttributes.position;if(e&&e.isGLBufferAttribute){et("BufferGeometry.computeBoundingSphere(): GLBufferAttribute requires a manual bounding sphere.",this),this.boundingSphere.set(new _,1/0);return}if(e){let n=this.boundingSphere.center;if(di.setFromBufferAttribute(e),t)for(let s=0,o=t.length;s<o;s++){let a=t[s];Wo.setFromBufferAttribute(a),this.morphTargetsRelative?(_n.addVectors(di.min,Wo.min),di.expandByPoint(_n),_n.addVectors(di.max,Wo.max),di.expandByPoint(_n)):(di.expandByPoint(Wo.min),di.expandByPoint(Wo.max))}di.getCenter(n);let r=0;for(let s=0,o=e.count;s<o;s++)_n.fromBufferAttribute(e,s),r=Math.max(r,n.distanceToSquared(_n));if(t)for(let s=0,o=t.length;s<o;s++){let a=t[s],l=this.morphTargetsRelative;for(let c=0,h=a.count;c<h;c++)_n.fromBufferAttribute(a,c),l&&(js.fromBufferAttribute(e,c),_n.add(js)),r=Math.max(r,n.distanceToSquared(_n))}this.boundingSphere.radius=Math.sqrt(r),isNaN(this.boundingSphere.radius)&&et('BufferGeometry.computeBoundingSphere(): Computed radius is NaN. The "position" attribute is likely to have NaN values.',this)}}computeTangents(){let e=this.index,t=this.attributes;if(e===null||t.position===void 0||t.normal===void 0||t.uv===void 0){et("BufferGeometry: .computeTangents() failed. Missing required attributes (index, position, normal or uv)");return}let n=t.position,r=t.normal,s=t.uv,o=this.getAttribute("tangent");(o===void 0||o.count!==n.count)&&(o=new nn(new Float32Array(4*n.count),4),this.setAttribute("tangent",o));let a=[],l=[];for(let b=0;b<n.count;b++)a[b]=new _,l[b]=new _;let c=new _,h=new _,d=new _,u=new Y,f=new Y,p=new Y,x=new _,g=new _;function m(b,w,P){c.fromBufferAttribute(n,b),h.fromBufferAttribute(n,w),d.fromBufferAttribute(n,P),u.fromBufferAttribute(s,b),f.fromBufferAttribute(s,w),p.fromBufferAttribute(s,P),h.sub(c),d.sub(c),f.sub(u),p.sub(u);let L=1/(f.x*p.y-p.x*f.y);isFinite(L)&&(x.copy(h).multiplyScalar(p.y).addScaledVector(d,-f.y).multiplyScalar(L),g.copy(d).multiplyScalar(f.x).addScaledVector(h,-p.x).multiplyScalar(L),a[b].add(x),a[w].add(x),a[P].add(x),l[b].add(g),l[w].add(g),l[P].add(g))}let y=this.groups;y.length===0&&(y=[{start:0,count:e.count}]);for(let b=0,w=y.length;b<w;++b){let P=y[b],L=P.start,O=P.count;for(let D=L,U=L+O;D<U;D+=3)m(e.getX(D+0),e.getX(D+1),e.getX(D+2))}let S=new _,v=new _,A=new _,T=new _;function R(b){A.fromBufferAttribute(r,b),T.copy(A);let w=a[b];S.copy(w),S.sub(A.multiplyScalar(A.dot(w))).normalize(),v.crossVectors(T,w);let L=v.dot(l[b])<0?-1:1;o.setXYZW(b,S.x,S.y,S.z,L)}for(let b=0,w=y.length;b<w;++b){let P=y[b],L=P.start,O=P.count;for(let D=L,U=L+O;D<U;D+=3)R(e.getX(D+0)),R(e.getX(D+1)),R(e.getX(D+2))}this._transformed=!0}computeVertexNormals(){let e=this.index,t=this.getAttribute("position");if(t!==void 0){let n=this.getAttribute("normal");if(n===void 0||n.count!==t.count)n=new nn(new Float32Array(t.count*3),3),this.setAttribute("normal",n);else for(let u=0,f=n.count;u<f;u++)n.setXYZ(u,0,0,0);let r=new _,s=new _,o=new _,a=new _,l=new _,c=new _,h=new _,d=new _;if(e)for(let u=0,f=e.count;u<f;u+=3){let p=e.getX(u+0),x=e.getX(u+1),g=e.getX(u+2);r.fromBufferAttribute(t,p),s.fromBufferAttribute(t,x),o.fromBufferAttribute(t,g),h.subVectors(o,s),d.subVectors(r,s),h.cross(d),a.fromBufferAttribute(n,p),l.fromBufferAttribute(n,x),c.fromBufferAttribute(n,g),a.add(h),l.add(h),c.add(h),n.setXYZ(p,a.x,a.y,a.z),n.setXYZ(x,l.x,l.y,l.z),n.setXYZ(g,c.x,c.y,c.z)}else for(let u=0,f=t.count;u<f;u+=3)r.fromBufferAttribute(t,u+0),s.fromBufferAttribute(t,u+1),o.fromBufferAttribute(t,u+2),h.subVectors(o,s),d.subVectors(r,s),h.cross(d),n.setXYZ(u+0,h.x,h.y,h.z),n.setXYZ(u+1,h.x,h.y,h.z),n.setXYZ(u+2,h.x,h.y,h.z);this.normalizeNormals(),n.needsUpdate=!0}}normalizeNormals(){let e=this.attributes.normal;for(let t=0,n=e.count;t<n;t++)_n.fromBufferAttribute(e,t),_n.normalize(),e.setXYZ(t,_n.x,_n.y,_n.z)}toNonIndexed(){function e(a,l){let c=a.array,h=a.itemSize,d=a.normalized,u=new c.constructor(l.length*h),f=0,p=0;for(let x=0,g=l.length;x<g;x++){a.isInterleavedBufferAttribute?f=l[x]*a.data.stride+a.offset:f=l[x]*h;for(let m=0;m<h;m++)u[p++]=c[f++]}return new nn(u,h,d)}if(this.index===null)return Xe("BufferGeometry.toNonIndexed(): BufferGeometry is already non-indexed."),this;let t=new i,n=this.index.array,r=this.attributes;for(let a in r){let l=r[a],c=e(l,n);t.setAttribute(a,c)}let s=this.morphAttributes;for(let a in s){let l=[],c=s[a];for(let h=0,d=c.length;h<d;h++){let u=c[h],f=e(u,n);l.push(f)}t.morphAttributes[a]=l}t.morphTargetsRelative=this.morphTargetsRelative;let o=this.groups;for(let a=0,l=o.length;a<l;a++){let c=o[a];t.addGroup(c.start,c.count,c.materialIndex)}return t}toJSON(){let e={metadata:{version:4.7,type:"BufferGeometry",generator:"BufferGeometry.toJSON"}};if(e.uuid=this.uuid,e.type=this.parameters!==void 0&&this._transformed===!0?"BufferGeometry":this.type,this.name!==""&&(e.name=this.name),Object.keys(this.userData).length>0&&(e.userData=this.userData),this.parameters!==void 0&&this._transformed!==!0){let l=this.parameters;for(let c in l)l[c]!==void 0&&(e[c]=l[c]);return e}e.data={attributes:{}};let t=this.index;t!==null&&(e.data.index={type:t.array.constructor.name,array:Array.prototype.slice.call(t.array)});let n=this.attributes;for(let l in n){let c=n[l];e.data.attributes[l]=c.toJSON(e.data)}let r={},s=!1;for(let l in this.morphAttributes){let c=this.morphAttributes[l],h=[];for(let d=0,u=c.length;d<u;d++){let f=c[d];h.push(f.toJSON(e.data))}h.length>0&&(r[l]=h,s=!0)}s&&(e.data.morphAttributes=r,e.data.morphTargetsRelative=this.morphTargetsRelative);let o=this.groups;o.length>0&&(e.data.groups=JSON.parse(JSON.stringify(o)));let a=this.boundingSphere;return a!==null&&(e.data.boundingSphere=a.toJSON()),e}clone(){return new this.constructor().copy(this)}copy(e){this.index=null,this.attributes={},this.morphAttributes={},this.groups=[],this.boundingBox=null,this.boundingSphere=null;let t={};this.name=e.name;let n=e.index;n!==null&&this.setIndex(n.clone());let r=e.attributes;for(let c in r){let h=r[c];this.setAttribute(c,h.clone(t))}let s=e.morphAttributes;for(let c in s){let h=[],d=s[c];for(let u=0,f=d.length;u<f;u++)h.push(d[u].clone(t));this.morphAttributes[c]=h}this.morphTargetsRelative=e.morphTargetsRelative;let o=e.groups;for(let c=0,h=o.length;c<h;c++){let d=o[c];this.addGroup(d.start,d.count,d.materialIndex)}let a=e.boundingBox;a!==null&&(this.boundingBox=a.clone());let l=e.boundingSphere;return l!==null&&(this.boundingSphere=l.clone()),this.drawRange.start=e.drawRange.start,this.drawRange.count=e.drawRange.count,this.userData=e.userData,this._transformed=e._transformed,this}dispose(){this.dispatchEvent({type:"dispose"})}};var Ay=0,fi=class extends Ui{constructor(){super(),this.isMaterial=!0,Object.defineProperty(this,"id",{value:Ay++}),this.uuid=Ms(),this.name="",this.type="Material",this.blending=fr,this.side=dr,this.vertexColors=!1,this.opacity=1,this.transparent=!1,this.alphaHash=!1,this.blendSrc=kl,this.blendDst=Gl,this.blendEquation=Dr,this.blendSrcAlpha=null,this.blendDstAlpha=null,this.blendEquationAlpha=null,this.blendColor=new re(0,0,0),this.blendAlpha=0,this.depthFunc=ds,this.depthTest=!0,this.depthWrite=!0,this.stencilWriteMask=255,this.stencilFunc=sd,this.stencilRef=0,this.stencilFuncMask=255,this.stencilFail=hs,this.stencilZFail=hs,this.stencilZPass=hs,this.stencilWrite=!1,this.clippingPlanes=null,this.clipIntersection=!1,this.clipShadows=!1,this.shadowSide=null,this.colorWrite=!0,this.precision=null,this.polygonOffset=!1,this.polygonOffsetFactor=0,this.polygonOffsetUnits=0,this.dithering=!1,this.alphaToCoverage=!1,this.premultipliedAlpha=!1,this.forceSinglePass=!1,this.allowOverride=!0,this.visible=!0,this.toneMapped=!0,this.userData={},this.version=0,this._alphaTest=0}get alphaTest(){return this._alphaTest}set alphaTest(e){this._alphaTest>0!=e>0&&this.version++,this._alphaTest=e}onBeforeRender(){}onBeforeCompile(){}customProgramCacheKey(){return this.onBeforeCompile.toString()}setValues(e){if(e!==void 0)for(let t in e){let n=e[t];if(n===void 0){Xe(`Material: parameter '${t}' has value of undefined.`);continue}let r=this[t];if(r===void 0){Xe(`Material: '${t}' is not a property of THREE.${this.type}.`);continue}r&&r.isColor?r.set(n):r&&r.isVector2&&n&&n.isVector2||r&&r.isEuler&&n&&n.isEuler||r&&r.isVector3&&n&&n.isVector3?r.copy(n):this[t]=n}}toJSON(e){let t=e===void 0||typeof e=="string";t&&(e={textures:{},images:{}});let n={metadata:{version:4.7,type:"Material",generator:"Material.toJSON"}};n.uuid=this.uuid,n.type=this.type,this.name!==""&&(n.name=this.name),this.color&&this.color.isColor&&(n.color=this.color.getHex()),this.roughness!==void 0&&(n.roughness=this.roughness),this.metalness!==void 0&&(n.metalness=this.metalness),this.sheen!==void 0&&(n.sheen=this.sheen),this.sheenColor&&this.sheenColor.isColor&&(n.sheenColor=this.sheenColor.getHex()),this.sheenRoughness!==void 0&&(n.sheenRoughness=this.sheenRoughness),this.emissive&&this.emissive.isColor&&(n.emissive=this.emissive.getHex()),this.emissiveIntensity!==void 0&&this.emissiveIntensity!==1&&(n.emissiveIntensity=this.emissiveIntensity),this.specular&&this.specular.isColor&&(n.specular=this.specular.getHex()),this.specularIntensity!==void 0&&(n.specularIntensity=this.specularIntensity),this.specularColor&&this.specularColor.isColor&&(n.specularColor=this.specularColor.getHex()),this.shininess!==void 0&&(n.shininess=this.shininess),this.clearcoat!==void 0&&(n.clearcoat=this.clearcoat),this.clearcoatRoughness!==void 0&&(n.clearcoatRoughness=this.clearcoatRoughness),this.clearcoatMap&&this.clearcoatMap.isTexture&&(n.clearcoatMap=this.clearcoatMap.toJSON(e).uuid),this.clearcoatRoughnessMap&&this.clearcoatRoughnessMap.isTexture&&(n.clearcoatRoughnessMap=this.clearcoatRoughnessMap.toJSON(e).uuid),this.clearcoatNormalMap&&this.clearcoatNormalMap.isTexture&&(n.clearcoatNormalMap=this.clearcoatNormalMap.toJSON(e).uuid,n.clearcoatNormalScale=this.clearcoatNormalScale.toArray()),this.sheenColorMap&&this.sheenColorMap.isTexture&&(n.sheenColorMap=this.sheenColorMap.toJSON(e).uuid),this.sheenRoughnessMap&&this.sheenRoughnessMap.isTexture&&(n.sheenRoughnessMap=this.sheenRoughnessMap.toJSON(e).uuid),this.dispersion!==void 0&&(n.dispersion=this.dispersion),this.iridescence!==void 0&&(n.iridescence=this.iridescence),this.iridescenceIOR!==void 0&&(n.iridescenceIOR=this.iridescenceIOR),this.iridescenceThicknessRange!==void 0&&(n.iridescenceThicknessRange=this.iridescenceThicknessRange),this.iridescenceMap&&this.iridescenceMap.isTexture&&(n.iridescenceMap=this.iridescenceMap.toJSON(e).uuid),this.iridescenceThicknessMap&&this.iridescenceThicknessMap.isTexture&&(n.iridescenceThicknessMap=this.iridescenceThicknessMap.toJSON(e).uuid),this.anisotropy!==void 0&&(n.anisotropy=this.anisotropy),this.anisotropyRotation!==void 0&&(n.anisotropyRotation=this.anisotropyRotation),this.anisotropyMap&&this.anisotropyMap.isTexture&&(n.anisotropyMap=this.anisotropyMap.toJSON(e).uuid),this.map&&this.map.isTexture&&(n.map=this.map.toJSON(e).uuid),this.matcap&&this.matcap.isTexture&&(n.matcap=this.matcap.toJSON(e).uuid),this.alphaMap&&this.alphaMap.isTexture&&(n.alphaMap=this.alphaMap.toJSON(e).uuid),this.lightMap&&this.lightMap.isTexture&&(n.lightMap=this.lightMap.toJSON(e).uuid,n.lightMapIntensity=this.lightMapIntensity),this.aoMap&&this.aoMap.isTexture&&(n.aoMap=this.aoMap.toJSON(e).uuid,n.aoMapIntensity=this.aoMapIntensity),this.bumpMap&&this.bumpMap.isTexture&&(n.bumpMap=this.bumpMap.toJSON(e).uuid,n.bumpScale=this.bumpScale),this.normalMap&&this.normalMap.isTexture&&(n.normalMap=this.normalMap.toJSON(e).uuid,n.normalMapType=this.normalMapType,n.normalScale=this.normalScale.toArray()),this.displacementMap&&this.displacementMap.isTexture&&(n.displacementMap=this.displacementMap.toJSON(e).uuid,n.displacementScale=this.displacementScale,n.displacementBias=this.displacementBias),this.roughnessMap&&this.roughnessMap.isTexture&&(n.roughnessMap=this.roughnessMap.toJSON(e).uuid),this.metalnessMap&&this.metalnessMap.isTexture&&(n.metalnessMap=this.metalnessMap.toJSON(e).uuid),this.emissiveMap&&this.emissiveMap.isTexture&&(n.emissiveMap=this.emissiveMap.toJSON(e).uuid),this.specularMap&&this.specularMap.isTexture&&(n.specularMap=this.specularMap.toJSON(e).uuid),this.specularIntensityMap&&this.specularIntensityMap.isTexture&&(n.specularIntensityMap=this.specularIntensityMap.toJSON(e).uuid),this.specularColorMap&&this.specularColorMap.isTexture&&(n.specularColorMap=this.specularColorMap.toJSON(e).uuid),this.envMap&&this.envMap.isTexture&&(n.envMap=this.envMap.toJSON(e).uuid,this.combine!==void 0&&(n.combine=this.combine)),this.envMapRotation!==void 0&&(n.envMapRotation=this.envMapRotation.toArray()),this.envMapIntensity!==void 0&&(n.envMapIntensity=this.envMapIntensity),this.reflectivity!==void 0&&(n.reflectivity=this.reflectivity),this.refractionRatio!==void 0&&(n.refractionRatio=this.refractionRatio),this.gradientMap&&this.gradientMap.isTexture&&(n.gradientMap=this.gradientMap.toJSON(e).uuid),this.transmission!==void 0&&(n.transmission=this.transmission),this.transmissionMap&&this.transmissionMap.isTexture&&(n.transmissionMap=this.transmissionMap.toJSON(e).uuid),this.thickness!==void 0&&(n.thickness=this.thickness),this.thicknessMap&&this.thicknessMap.isTexture&&(n.thicknessMap=this.thicknessMap.toJSON(e).uuid),this.attenuationDistance!==void 0&&this.attenuationDistance!==1/0&&(n.attenuationDistance=this.attenuationDistance),this.attenuationColor!==void 0&&(n.attenuationColor=this.attenuationColor.getHex()),this.size!==void 0&&(n.size=this.size),this.shadowSide!==null&&(n.shadowSide=this.shadowSide),this.sizeAttenuation!==void 0&&(n.sizeAttenuation=this.sizeAttenuation),this.blending!==fr&&(n.blending=this.blending),this.side!==dr&&(n.side=this.side),this.vertexColors===!0&&(n.vertexColors=!0),this.opacity<1&&(n.opacity=this.opacity),this.transparent===!0&&(n.transparent=!0),this.blendSrc!==kl&&(n.blendSrc=this.blendSrc),this.blendDst!==Gl&&(n.blendDst=this.blendDst),this.blendEquation!==Dr&&(n.blendEquation=this.blendEquation),this.blendSrcAlpha!==null&&(n.blendSrcAlpha=this.blendSrcAlpha),this.blendDstAlpha!==null&&(n.blendDstAlpha=this.blendDstAlpha),this.blendEquationAlpha!==null&&(n.blendEquationAlpha=this.blendEquationAlpha),this.blendColor&&this.blendColor.isColor&&(n.blendColor=this.blendColor.getHex()),this.blendAlpha!==0&&(n.blendAlpha=this.blendAlpha),this.depthFunc!==ds&&(n.depthFunc=this.depthFunc),this.depthTest===!1&&(n.depthTest=this.depthTest),this.depthWrite===!1&&(n.depthWrite=this.depthWrite),this.colorWrite===!1&&(n.colorWrite=this.colorWrite),this.stencilWriteMask!==255&&(n.stencilWriteMask=this.stencilWriteMask),this.stencilFunc!==sd&&(n.stencilFunc=this.stencilFunc),this.stencilRef!==0&&(n.stencilRef=this.stencilRef),this.stencilFuncMask!==255&&(n.stencilFuncMask=this.stencilFuncMask),this.stencilFail!==hs&&(n.stencilFail=this.stencilFail),this.stencilZFail!==hs&&(n.stencilZFail=this.stencilZFail),this.stencilZPass!==hs&&(n.stencilZPass=this.stencilZPass),this.stencilWrite===!0&&(n.stencilWrite=this.stencilWrite),this.rotation!==void 0&&this.rotation!==0&&(n.rotation=this.rotation),this.polygonOffset===!0&&(n.polygonOffset=!0),this.polygonOffsetFactor!==0&&(n.polygonOffsetFactor=this.polygonOffsetFactor),this.polygonOffsetUnits!==0&&(n.polygonOffsetUnits=this.polygonOffsetUnits),this.linewidth!==void 0&&this.linewidth!==1&&(n.linewidth=this.linewidth),this.dashSize!==void 0&&(n.dashSize=this.dashSize),this.gapSize!==void 0&&(n.gapSize=this.gapSize),this.scale!==void 0&&(n.scale=this.scale),this.dithering===!0&&(n.dithering=!0),this.alphaTest>0&&(n.alphaTest=this.alphaTest),this.alphaHash===!0&&(n.alphaHash=!0),this.alphaToCoverage===!0&&(n.alphaToCoverage=!0),this.premultipliedAlpha===!0&&(n.premultipliedAlpha=!0),this.forceSinglePass===!0&&(n.forceSinglePass=!0),this.allowOverride===!1&&(n.allowOverride=!1),this.wireframe===!0&&(n.wireframe=!0),this.wireframeLinewidth>1&&(n.wireframeLinewidth=this.wireframeLinewidth),this.wireframeLinecap!=="round"&&(n.wireframeLinecap=this.wireframeLinecap),this.wireframeLinejoin!=="round"&&(n.wireframeLinejoin=this.wireframeLinejoin),this.flatShading===!0&&(n.flatShading=!0),this.visible===!1&&(n.visible=!1),this.toneMapped===!1&&(n.toneMapped=!1),this.fog===!1&&(n.fog=!1),Object.keys(this.userData).length>0&&(n.userData=this.userData);function r(s){let o=[];for(let a in s){let l=s[a];delete l.metadata,o.push(l)}return o}if(t){let s=r(e.textures),o=r(e.images);s.length>0&&(n.textures=s),o.length>0&&(n.images=o)}return n}fromJSON(e,t){if(e.uuid!==void 0&&(this.uuid=e.uuid),e.name!==void 0&&(this.name=e.name),e.color!==void 0&&this.color!==void 0&&this.color.setHex(e.color),e.roughness!==void 0&&(this.roughness=e.roughness),e.metalness!==void 0&&(this.metalness=e.metalness),e.sheen!==void 0&&(this.sheen=e.sheen),e.sheenColor!==void 0&&(this.sheenColor=new re().setHex(e.sheenColor)),e.sheenRoughness!==void 0&&(this.sheenRoughness=e.sheenRoughness),e.emissive!==void 0&&this.emissive!==void 0&&this.emissive.setHex(e.emissive),e.specular!==void 0&&this.specular!==void 0&&this.specular.setHex(e.specular),e.specularIntensity!==void 0&&(this.specularIntensity=e.specularIntensity),e.specularColor!==void 0&&this.specularColor!==void 0&&this.specularColor.setHex(e.specularColor),e.shininess!==void 0&&(this.shininess=e.shininess),e.clearcoat!==void 0&&(this.clearcoat=e.clearcoat),e.clearcoatRoughness!==void 0&&(this.clearcoatRoughness=e.clearcoatRoughness),e.dispersion!==void 0&&(this.dispersion=e.dispersion),e.iridescence!==void 0&&(this.iridescence=e.iridescence),e.iridescenceIOR!==void 0&&(this.iridescenceIOR=e.iridescenceIOR),e.iridescenceThicknessRange!==void 0&&(this.iridescenceThicknessRange=e.iridescenceThicknessRange),e.transmission!==void 0&&(this.transmission=e.transmission),e.thickness!==void 0&&(this.thickness=e.thickness),e.attenuationDistance!==void 0&&(this.attenuationDistance=e.attenuationDistance),e.attenuationColor!==void 0&&this.attenuationColor!==void 0&&this.attenuationColor.setHex(e.attenuationColor),e.anisotropy!==void 0&&(this.anisotropy=e.anisotropy),e.anisotropyRotation!==void 0&&(this.anisotropyRotation=e.anisotropyRotation),e.fog!==void 0&&(this.fog=e.fog),e.flatShading!==void 0&&(this.flatShading=e.flatShading),e.blending!==void 0&&(this.blending=e.blending),e.combine!==void 0&&(this.combine=e.combine),e.side!==void 0&&(this.side=e.side),e.shadowSide!==void 0&&(this.shadowSide=e.shadowSide),e.opacity!==void 0&&(this.opacity=e.opacity),e.transparent!==void 0&&(this.transparent=e.transparent),e.alphaTest!==void 0&&(this.alphaTest=e.alphaTest),e.alphaHash!==void 0&&(this.alphaHash=e.alphaHash),e.depthFunc!==void 0&&(this.depthFunc=e.depthFunc),e.depthTest!==void 0&&(this.depthTest=e.depthTest),e.depthWrite!==void 0&&(this.depthWrite=e.depthWrite),e.colorWrite!==void 0&&(this.colorWrite=e.colorWrite),e.blendSrc!==void 0&&(this.blendSrc=e.blendSrc),e.blendDst!==void 0&&(this.blendDst=e.blendDst),e.blendEquation!==void 0&&(this.blendEquation=e.blendEquation),e.blendSrcAlpha!==void 0&&(this.blendSrcAlpha=e.blendSrcAlpha),e.blendDstAlpha!==void 0&&(this.blendDstAlpha=e.blendDstAlpha),e.blendEquationAlpha!==void 0&&(this.blendEquationAlpha=e.blendEquationAlpha),e.blendColor!==void 0&&this.blendColor!==void 0&&this.blendColor.setHex(e.blendColor),e.blendAlpha!==void 0&&(this.blendAlpha=e.blendAlpha),e.stencilWriteMask!==void 0&&(this.stencilWriteMask=e.stencilWriteMask),e.stencilFunc!==void 0&&(this.stencilFunc=e.stencilFunc),e.stencilRef!==void 0&&(this.stencilRef=e.stencilRef),e.stencilFuncMask!==void 0&&(this.stencilFuncMask=e.stencilFuncMask),e.stencilFail!==void 0&&(this.stencilFail=e.stencilFail),e.stencilZFail!==void 0&&(this.stencilZFail=e.stencilZFail),e.stencilZPass!==void 0&&(this.stencilZPass=e.stencilZPass),e.stencilWrite!==void 0&&(this.stencilWrite=e.stencilWrite),e.wireframe!==void 0&&(this.wireframe=e.wireframe),e.wireframeLinewidth!==void 0&&(this.wireframeLinewidth=e.wireframeLinewidth),e.wireframeLinecap!==void 0&&(this.wireframeLinecap=e.wireframeLinecap),e.wireframeLinejoin!==void 0&&(this.wireframeLinejoin=e.wireframeLinejoin),e.rotation!==void 0&&(this.rotation=e.rotation),e.linewidth!==void 0&&(this.linewidth=e.linewidth),e.dashSize!==void 0&&(this.dashSize=e.dashSize),e.gapSize!==void 0&&(this.gapSize=e.gapSize),e.scale!==void 0&&(this.scale=e.scale),e.polygonOffset!==void 0&&(this.polygonOffset=e.polygonOffset),e.polygonOffsetFactor!==void 0&&(this.polygonOffsetFactor=e.polygonOffsetFactor),e.polygonOffsetUnits!==void 0&&(this.polygonOffsetUnits=e.polygonOffsetUnits),e.dithering!==void 0&&(this.dithering=e.dithering),e.alphaToCoverage!==void 0&&(this.alphaToCoverage=e.alphaToCoverage),e.premultipliedAlpha!==void 0&&(this.premultipliedAlpha=e.premultipliedAlpha),e.forceSinglePass!==void 0&&(this.forceSinglePass=e.forceSinglePass),e.allowOverride!==void 0&&(this.allowOverride=e.allowOverride),e.visible!==void 0&&(this.visible=e.visible),e.toneMapped!==void 0&&(this.toneMapped=e.toneMapped),e.userData!==void 0&&(this.userData=e.userData),e.vertexColors!==void 0&&(typeof e.vertexColors=="number"?this.vertexColors=e.vertexColors>0:this.vertexColors=e.vertexColors),e.size!==void 0&&(this.size=e.size),e.sizeAttenuation!==void 0&&(this.sizeAttenuation=e.sizeAttenuation),e.map!==void 0&&(this.map=t[e.map]||null),e.matcap!==void 0&&(this.matcap=t[e.matcap]||null),e.alphaMap!==void 0&&(this.alphaMap=t[e.alphaMap]||null),e.bumpMap!==void 0&&(this.bumpMap=t[e.bumpMap]||null),e.bumpScale!==void 0&&(this.bumpScale=e.bumpScale),e.normalMap!==void 0&&(this.normalMap=t[e.normalMap]||null),e.normalMapType!==void 0&&(this.normalMapType=e.normalMapType),e.normalScale!==void 0){let n=e.normalScale;Array.isArray(n)===!1&&(n=[n,n]),this.normalScale=new Y().fromArray(n)}return e.displacementMap!==void 0&&(this.displacementMap=t[e.displacementMap]||null),e.displacementScale!==void 0&&(this.displacementScale=e.displacementScale),e.displacementBias!==void 0&&(this.displacementBias=e.displacementBias),e.roughnessMap!==void 0&&(this.roughnessMap=t[e.roughnessMap]||null),e.metalnessMap!==void 0&&(this.metalnessMap=t[e.metalnessMap]||null),e.emissiveMap!==void 0&&(this.emissiveMap=t[e.emissiveMap]||null),e.emissiveIntensity!==void 0&&(this.emissiveIntensity=e.emissiveIntensity),e.specularMap!==void 0&&(this.specularMap=t[e.specularMap]||null),e.specularIntensityMap!==void 0&&(this.specularIntensityMap=t[e.specularIntensityMap]||null),e.specularColorMap!==void 0&&(this.specularColorMap=t[e.specularColorMap]||null),e.envMap!==void 0&&(this.envMap=t[e.envMap]||null),e.envMapRotation!==void 0&&this.envMapRotation.fromArray(e.envMapRotation),e.envMapIntensity!==void 0&&(this.envMapIntensity=e.envMapIntensity),e.reflectivity!==void 0&&(this.reflectivity=e.reflectivity),e.refractionRatio!==void 0&&(this.refractionRatio=e.refractionRatio),e.lightMap!==void 0&&(this.lightMap=t[e.lightMap]||null),e.lightMapIntensity!==void 0&&(this.lightMapIntensity=e.lightMapIntensity),e.aoMap!==void 0&&(this.aoMap=t[e.aoMap]||null),e.aoMapIntensity!==void 0&&(this.aoMapIntensity=e.aoMapIntensity),e.gradientMap!==void 0&&(this.gradientMap=t[e.gradientMap]||null),e.clearcoatMap!==void 0&&(this.clearcoatMap=t[e.clearcoatMap]||null),e.clearcoatRoughnessMap!==void 0&&(this.clearcoatRoughnessMap=t[e.clearcoatRoughnessMap]||null),e.clearcoatNormalMap!==void 0&&(this.clearcoatNormalMap=t[e.clearcoatNormalMap]||null),e.clearcoatNormalScale!==void 0&&(this.clearcoatNormalScale=new Y().fromArray(e.clearcoatNormalScale)),e.iridescenceMap!==void 0&&(this.iridescenceMap=t[e.iridescenceMap]||null),e.iridescenceThicknessMap!==void 0&&(this.iridescenceThicknessMap=t[e.iridescenceThicknessMap]||null),e.transmissionMap!==void 0&&(this.transmissionMap=t[e.transmissionMap]||null),e.thicknessMap!==void 0&&(this.thicknessMap=t[e.thicknessMap]||null),e.anisotropyMap!==void 0&&(this.anisotropyMap=t[e.anisotropyMap]||null),e.sheenColorMap!==void 0&&(this.sheenColorMap=t[e.sheenColorMap]||null),e.sheenRoughnessMap!==void 0&&(this.sheenRoughnessMap=t[e.sheenRoughnessMap]||null),this}clone(){return new this.constructor().copy(this)}copy(e){this.name=e.name,this.blending=e.blending,this.side=e.side,this.vertexColors=e.vertexColors,this.opacity=e.opacity,this.transparent=e.transparent,this.blendSrc=e.blendSrc,this.blendDst=e.blendDst,this.blendEquation=e.blendEquation,this.blendSrcAlpha=e.blendSrcAlpha,this.blendDstAlpha=e.blendDstAlpha,this.blendEquationAlpha=e.blendEquationAlpha,this.blendColor.copy(e.blendColor),this.blendAlpha=e.blendAlpha,this.depthFunc=e.depthFunc,this.depthTest=e.depthTest,this.depthWrite=e.depthWrite,this.stencilWriteMask=e.stencilWriteMask,this.stencilFunc=e.stencilFunc,this.stencilRef=e.stencilRef,this.stencilFuncMask=e.stencilFuncMask,this.stencilFail=e.stencilFail,this.stencilZFail=e.stencilZFail,this.stencilZPass=e.stencilZPass,this.stencilWrite=e.stencilWrite;let t=e.clippingPlanes,n=null;if(t!==null){let r=t.length;n=new Array(r);for(let s=0;s!==r;++s)n[s]=t[s].clone()}return this.clippingPlanes=n,this.clipIntersection=e.clipIntersection,this.clipShadows=e.clipShadows,this.shadowSide=e.shadowSide,this.colorWrite=e.colorWrite,this.precision=e.precision,this.polygonOffset=e.polygonOffset,this.polygonOffsetFactor=e.polygonOffsetFactor,this.polygonOffsetUnits=e.polygonOffsetUnits,this.dithering=e.dithering,this.alphaTest=e.alphaTest,this.alphaHash=e.alphaHash,this.alphaToCoverage=e.alphaToCoverage,this.premultipliedAlpha=e.premultipliedAlpha,this.forceSinglePass=e.forceSinglePass,this.allowOverride=e.allowOverride,this.visible=e.visible,this.toneMapped=e.toneMapped,this.userData=JSON.parse(JSON.stringify(e.userData)),this}dispose(){this.dispatchEvent({type:"dispose"})}set needsUpdate(e){e===!0&&this.version++}};var hr=new _,Xu=new _,bl=new _,Pr=new _,Yu=new _,Ml=new _,Ku=new _,Fr=class{constructor(e=new _,t=new _(0,0,-1)){this.origin=e,this.direction=t}set(e,t){return this.origin.copy(e),this.direction.copy(t),this}copy(e){return this.origin.copy(e.origin),this.direction.copy(e.direction),this}at(e,t){return t.copy(this.origin).addScaledVector(this.direction,e)}lookAt(e){return this.direction.copy(e).sub(this.origin).normalize(),this}recast(e){return this.origin.copy(this.at(e,hr)),this}closestPointToPoint(e,t){t.subVectors(e,this.origin);let n=t.dot(this.direction);return n<0?t.copy(this.origin):t.copy(this.origin).addScaledVector(this.direction,n)}distanceToPoint(e){return Math.sqrt(this.distanceSqToPoint(e))}distanceSqToPoint(e){let t=hr.subVectors(e,this.origin).dot(this.direction);return t<0?this.origin.distanceToSquared(e):(hr.copy(this.origin).addScaledVector(this.direction,t),hr.distanceToSquared(e))}distanceSqToSegment(e,t,n,r){Xu.copy(e).add(t).multiplyScalar(.5),bl.copy(t).sub(e).normalize(),Pr.copy(this.origin).sub(Xu);let s=e.distanceTo(t)*.5,o=-this.direction.dot(bl),a=Pr.dot(this.direction),l=-Pr.dot(bl),c=Pr.lengthSq(),h=Math.abs(1-o*o),d,u,f,p;if(h>0)if(d=o*l-a,u=o*a-l,p=s*h,d>=0)if(u>=-p)if(u<=p){let x=1/h;d*=x,u*=x,f=d*(d+o*u+2*a)+u*(o*d+u+2*l)+c}else u=s,d=Math.max(0,-(o*u+a)),f=-d*d+u*(u+2*l)+c;else u=-s,d=Math.max(0,-(o*u+a)),f=-d*d+u*(u+2*l)+c;else u<=-p?(d=Math.max(0,-(-o*s+a)),u=d>0?-s:Math.min(Math.max(-s,-l),s),f=-d*d+u*(u+2*l)+c):u<=p?(d=0,u=Math.min(Math.max(-s,-l),s),f=u*(u+2*l)+c):(d=Math.max(0,-(o*s+a)),u=d>0?s:Math.min(Math.max(-s,-l),s),f=-d*d+u*(u+2*l)+c);else u=o>0?-s:s,d=Math.max(0,-(o*u+a)),f=-d*d+u*(u+2*l)+c;return n&&n.copy(this.origin).addScaledVector(this.direction,d),r&&r.copy(Xu).addScaledVector(bl,u),f}intersectSphere(e,t){hr.subVectors(e.center,this.origin);let n=hr.dot(this.direction),r=hr.dot(hr)-n*n,s=e.radius*e.radius;if(r>s)return null;let o=Math.sqrt(s-r),a=n-o,l=n+o;return l<0?null:a<0?this.at(l,t):this.at(a,t)}intersectsSphere(e){return e.radius<0?!1:this.distanceSqToPoint(e.center)<=e.radius*e.radius}distanceToPlane(e){let t=e.normal.dot(this.direction);if(t===0)return e.distanceToPoint(this.origin)===0?0:null;let n=-(this.origin.dot(e.normal)+e.constant)/t;return n>=0?n:null}intersectPlane(e,t){let n=this.distanceToPlane(e);return n===null?null:this.at(n,t)}intersectsPlane(e){let t=e.distanceToPoint(this.origin);return t===0||e.normal.dot(this.direction)*t<0}intersectBox(e,t){let n,r,s,o,a,l,c=1/this.direction.x,h=1/this.direction.y,d=1/this.direction.z,u=this.origin;return c>=0?(n=(e.min.x-u.x)*c,r=(e.max.x-u.x)*c):(n=(e.max.x-u.x)*c,r=(e.min.x-u.x)*c),h>=0?(s=(e.min.y-u.y)*h,o=(e.max.y-u.y)*h):(s=(e.max.y-u.y)*h,o=(e.min.y-u.y)*h),n>o||s>r||((s>n||isNaN(n))&&(n=s),(o<r||isNaN(r))&&(r=o),d>=0?(a=(e.min.z-u.z)*d,l=(e.max.z-u.z)*d):(a=(e.max.z-u.z)*d,l=(e.min.z-u.z)*d),n>l||a>r)||((a>n||n!==n)&&(n=a),(l<r||r!==r)&&(r=l),r<0)?null:this.at(n>=0?n:r,t)}intersectsBox(e){return this.intersectBox(e,hr)!==null}intersectTriangle(e,t,n,r,s){Yu.subVectors(t,e),Ml.subVectors(n,e),Ku.crossVectors(Yu,Ml);let o=this.direction.dot(Ku),a;if(o>0){if(r)return null;a=1}else if(o<0)a=-1,o=-o;else return null;Pr.subVectors(this.origin,e);let l=a*this.direction.dot(Ml.crossVectors(Pr,Ml));if(l<0)return null;let c=a*this.direction.dot(Yu.cross(Pr));if(c<0||l+c>o)return null;let h=-a*Pr.dot(Ku);return h<0?null:this.at(h/o,s)}applyMatrix4(e){return this.origin.applyMatrix4(e),this.direction.transformDirection(e),this}equals(e){return e.origin.equals(this.origin)&&e.direction.equals(this.direction)}clone(){return new this.constructor().copy(this)}},Ct=class extends fi{constructor(e){super(),this.isMeshBasicMaterial=!0,this.type="MeshBasicMaterial",this.color=new re(16777215),this.map=null,this.lightMap=null,this.lightMapIntensity=1,this.aoMap=null,this.aoMapIntensity=1,this.specularMap=null,this.alphaMap=null,this.envMap=null,this.envMapRotation=new Br,this.combine=yd,this.reflectivity=1,this.refractionRatio=.98,this.wireframe=!1,this.wireframeLinewidth=1,this.wireframeLinecap="round",this.wireframeLinejoin="round",this.fog=!0,this.setValues(e)}copy(e){return super.copy(e),this.color.copy(e.color),this.map=e.map,this.lightMap=e.lightMap,this.lightMapIntensity=e.lightMapIntensity,this.aoMap=e.aoMap,this.aoMapIntensity=e.aoMapIntensity,this.specularMap=e.specularMap,this.alphaMap=e.alphaMap,this.envMap=e.envMap,this.envMapRotation.copy(e.envMapRotation),this.combine=e.combine,this.reflectivity=e.reflectivity,this.refractionRatio=e.refractionRatio,this.wireframe=e.wireframe,this.wireframeLinewidth=e.wireframeLinewidth,this.wireframeLinecap=e.wireframeLinecap,this.wireframeLinejoin=e.wireframeLinejoin,this.fog=e.fog,this}},wp=new Ve,ls=new Fr,Sl=new wi,Ap=new _,El=new _,_l=new _,Tl=new _,qu=new _,wl=new _,Rp=new _,Al=new _,Ae=class extends fn{constructor(e=new Dt,t=new Ct){super(),this.isMesh=!0,this.type="Mesh",this.geometry=e,this.material=t,this.morphTargetDictionary=void 0,this.morphTargetInfluences=void 0,this.count=1,this.updateMorphTargets()}copy(e,t){return super.copy(e,t),e.morphTargetInfluences!==void 0&&(this.morphTargetInfluences=e.morphTargetInfluences.slice()),e.morphTargetDictionary!==void 0&&(this.morphTargetDictionary=Object.assign({},e.morphTargetDictionary)),this.material=Array.isArray(e.material)?e.material.slice():e.material,this.geometry=e.geometry,this}updateMorphTargets(){let t=this.geometry.morphAttributes,n=Object.keys(t);if(n.length>0){let r=t[n[0]];if(r!==void 0){this.morphTargetInfluences=[],this.morphTargetDictionary={};for(let s=0,o=r.length;s<o;s++){let a=r[s].name||String(s);this.morphTargetInfluences.push(0),this.morphTargetDictionary[a]=s}}}}getVertexPosition(e,t){let n=this.geometry,r=n.attributes.position,s=n.morphAttributes.position,o=n.morphTargetsRelative;t.fromBufferAttribute(r,e);let a=this.morphTargetInfluences;if(s&&a){wl.set(0,0,0);for(let l=0,c=s.length;l<c;l++){let h=a[l],d=s[l];h!==0&&(qu.fromBufferAttribute(d,e),o?wl.addScaledVector(qu,h):wl.addScaledVector(qu.sub(t),h))}t.add(wl)}return t}raycast(e,t){let n=this.geometry,r=this.material,s=this.matrixWorld;r!==void 0&&(n.boundingSphere===null&&n.computeBoundingSphere(),Sl.copy(n.boundingSphere),Sl.applyMatrix4(s),ls.copy(e.ray).recast(e.near),!(Sl.containsPoint(ls.origin)===!1&&(ls.intersectSphere(Sl,Ap)===null||ls.origin.distanceToSquared(Ap)>(e.far-e.near)**2))&&(wp.copy(s).invert(),ls.copy(e.ray).applyMatrix4(wp),!(n.boundingBox!==null&&ls.intersectsBox(n.boundingBox)===!1)&&this._computeIntersections(e,t,ls)))}_computeIntersections(e,t,n){let r,s=this.geometry,o=this.material,a=s.index,l=s.attributes.position,c=s.attributes.uv,h=s.attributes.uv1,d=s.attributes.normal,u=s.groups,f=s.drawRange;if(a!==null)if(Array.isArray(o))for(let p=0,x=u.length;p<x;p++){let g=u[p],m=o[g.materialIndex],y=Math.max(g.start,f.start),S=Math.min(a.count,Math.min(g.start+g.count,f.start+f.count));for(let v=y,A=S;v<A;v+=3){let T=a.getX(v),R=a.getX(v+1),b=a.getX(v+2);r=Rl(this,m,e,n,c,h,d,T,R,b),r&&(r.faceIndex=Math.floor(v/3),r.face.materialIndex=g.materialIndex,t.push(r))}}else{let p=Math.max(0,f.start),x=Math.min(a.count,f.start+f.count);for(let g=p,m=x;g<m;g+=3){let y=a.getX(g),S=a.getX(g+1),v=a.getX(g+2);r=Rl(this,o,e,n,c,h,d,y,S,v),r&&(r.faceIndex=Math.floor(g/3),t.push(r))}}else if(l!==void 0)if(Array.isArray(o))for(let p=0,x=u.length;p<x;p++){let g=u[p],m=o[g.materialIndex],y=Math.max(g.start,f.start),S=Math.min(l.count,Math.min(g.start+g.count,f.start+f.count));for(let v=y,A=S;v<A;v+=3){let T=v,R=v+1,b=v+2;r=Rl(this,m,e,n,c,h,d,T,R,b),r&&(r.faceIndex=Math.floor(v/3),r.face.materialIndex=g.materialIndex,t.push(r))}}else{let p=Math.max(0,f.start),x=Math.min(l.count,f.start+f.count);for(let g=p,m=x;g<m;g+=3){let y=g,S=g+1,v=g+2;r=Rl(this,o,e,n,c,h,d,y,S,v),r&&(r.faceIndex=Math.floor(g/3),t.push(r))}}}};function Ry(i,e,t,n,r,s,o,a){let l;if(e.side===jn?l=n.intersectTriangle(o,s,r,!0,a):l=n.intersectTriangle(r,s,o,e.side===dr,a),l===null)return null;Al.copy(a),Al.applyMatrix4(i.matrixWorld);let c=t.ray.origin.distanceTo(Al);return c<t.near||c>t.far?null:{distance:c,point:Al.clone(),object:i}}function Rl(i,e,t,n,r,s,o,a,l,c){i.getVertexPosition(a,El),i.getVertexPosition(l,_l),i.getVertexPosition(c,Tl);let h=Ry(i,e,t,n,El,_l,Tl,Rp);if(h){let d=new _;Ir.getBarycoord(Rp,El,_l,Tl,d),r&&(h.uv=Ir.getInterpolatedAttribute(r,a,l,c,d,new Y)),s&&(h.uv1=Ir.getInterpolatedAttribute(s,a,l,c,d,new Y)),o&&(h.normal=Ir.getInterpolatedAttribute(o,a,l,c,d,new _),h.normal.dot(n.direction)>0&&h.normal.multiplyScalar(-1));let u={a,b:l,c,normal:new _,materialIndex:0};Ir.getNormal(El,_l,Tl,u.normal),h.face=u,h.barycoord=d}return h}var pr=class extends Tn{constructor(e=null,t=1,n=1,r,s,o,a,l,c=Zt,h=Zt,d,u){super(null,o,a,l,c,h,r,s,d,u),this.isDataTexture=!0,this.image={data:e,width:t,height:n},this.generateMipmaps=!1,this.flipY=!1,this.unpackAlignment=1}};var Zn=class extends nn{constructor(e,t,n,r=1){super(e,t,n),this.isInstancedBufferAttribute=!0,this.meshPerAttribute=r}copy(e){return super.copy(e),this.meshPerAttribute=e.meshPerAttribute,this}toJSON(){let e=super.toJSON();return e.meshPerAttribute=this.meshPerAttribute,e.isInstancedBufferAttribute=!0,e}},Js=new Ve,Cp=new Ve,Cl=[],Pp=new pn,Cy=new Ve,Xo=new Ae,Yo=new wi,rn=class extends Ae{constructor(e,t,n){super(e,t),this.isInstancedMesh=!0,this.instanceMatrix=new Zn(new Float32Array(n*16),16),this.instanceColor=null,this.morphTexture=null,this.count=n,this.boundingBox=null,this.boundingSphere=null;for(let r=0;r<n;r++)this.setMatrixAt(r,Cy)}computeBoundingBox(){let e=this.geometry,t=this.count;this.boundingBox===null&&(this.boundingBox=new pn),e.boundingBox===null&&e.computeBoundingBox(),this.boundingBox.makeEmpty();for(let n=0;n<t;n++)this.getMatrixAt(n,Js),Pp.copy(e.boundingBox).applyMatrix4(Js),this.boundingBox.union(Pp)}computeBoundingSphere(){let e=this.geometry,t=this.count;this.boundingSphere===null&&(this.boundingSphere=new wi),e.boundingSphere===null&&e.computeBoundingSphere(),this.boundingSphere.makeEmpty();for(let n=0;n<t;n++)this.getMatrixAt(n,Js),Yo.copy(e.boundingSphere).applyMatrix4(Js),this.boundingSphere.union(Yo)}copy(e,t){return super.copy(e,t),this.instanceMatrix.copy(e.instanceMatrix),e.morphTexture!==null&&(this.morphTexture=e.morphTexture.clone()),e.instanceColor!==null&&(this.instanceColor=e.instanceColor.clone()),this.count=e.count,e.boundingBox!==null&&(this.boundingBox=e.boundingBox.clone()),e.boundingSphere!==null&&(this.boundingSphere=e.boundingSphere.clone()),this}getColorAt(e,t){return this.instanceColor===null?t.setRGB(1,1,1):t.fromArray(this.instanceColor.array,e*3)}getMatrixAt(e,t){return t.fromArray(this.instanceMatrix.array,e*16)}getMorphAt(e,t){let n=t.morphTargetInfluences,r=this.morphTexture.source.data.data,s=n.length+1,o=e*s+1;for(let a=0;a<n.length;a++)n[a]=r[o+a]}raycast(e,t){let n=this.matrixWorld,r=this.count;if(Xo.geometry=this.geometry,Xo.material=this.material,Xo.material!==void 0&&(this.boundingSphere===null&&this.computeBoundingSphere(),Yo.copy(this.boundingSphere),Yo.applyMatrix4(n),e.ray.intersectsSphere(Yo)!==!1))for(let s=0;s<r;s++){this.getMatrixAt(s,Js),Cp.multiplyMatrices(n,Js),Xo.matrixWorld=Cp,Xo.raycast(e,Cl);for(let o=0,a=Cl.length;o<a;o++){let l=Cl[o];l.instanceId=s,l.object=this,t.push(l)}Cl.length=0}}setColorAt(e,t){return this.instanceColor===null&&(this.instanceColor=new Zn(new Float32Array(this.instanceMatrix.count*3).fill(1),3)),t.toArray(this.instanceColor.array,e*3),this}setMatrixAt(e,t){return t.toArray(this.instanceMatrix.array,e*16),this}setMorphAt(e,t){let n=t.morphTargetInfluences,r=n.length+1;this.morphTexture===null&&(this.morphTexture=new pr(new Float32Array(r*this.count),r,this.count,po,Ri));let s=this.morphTexture.source.data.data,o=0;for(let c=0;c<n.length;c++)o+=n[c];let a=this.geometry.morphTargetsRelative?1:1-o,l=r*e;return s[l]=a,s.set(n,l+1),this}updateMorphTargets(){}dispose(){this.dispatchEvent({type:"dispose"}),this.morphTexture!==null&&(this.morphTexture.dispose(),this.morphTexture=null)}},Zu=new _,Py=new _,Ly=new ot,Rn=class{constructor(e=new _(1,0,0),t=0){this.isPlane=!0,this.normal=e,this.constant=t}set(e,t){return this.normal.copy(e),this.constant=t,this}setComponents(e,t,n,r){return this.normal.set(e,t,n),this.constant=r,this}setFromNormalAndCoplanarPoint(e,t){return this.normal.copy(e),this.constant=-t.dot(this.normal),this}setFromCoplanarPoints(e,t,n){let r=Zu.subVectors(n,t).cross(Py.subVectors(e,t)).normalize();return this.setFromNormalAndCoplanarPoint(r,e),this}copy(e){return this.normal.copy(e.normal),this.constant=e.constant,this}normalize(){let e=1/this.normal.length();return this.normal.multiplyScalar(e),this.constant*=e,this}negate(){return this.constant*=-1,this.normal.negate(),this}distanceToPoint(e){return this.normal.dot(e)+this.constant}distanceToSphere(e){return this.distanceToPoint(e.center)-e.radius}projectPoint(e,t){return t.copy(e).addScaledVector(this.normal,-this.distanceToPoint(e))}intersectLine(e,t,n=!0){let r=e.delta(Zu),s=this.normal.dot(r);if(s===0)return this.distanceToPoint(e.start)===0?t.copy(e.start):null;let o=-(e.start.dot(this.normal)+this.constant)/s;return n===!0&&(o<0||o>1)?null:t.copy(e.start).addScaledVector(r,o)}intersectsLine(e){let t=this.distanceToPoint(e.start),n=this.distanceToPoint(e.end);return t<0&&n>0||n<0&&t>0}intersectsBox(e){return e.intersectsPlane(this)}intersectsSphere(e){return e.intersectsPlane(this)}coplanarPoint(e){return e.copy(this.normal).multiplyScalar(-this.constant)}applyMatrix4(e,t){let n=t||Ly.getNormalMatrix(e),r=this.coplanarPoint(Zu).applyMatrix4(e),s=this.normal.applyMatrix3(n).normalize();return this.constant=-r.dot(s),this}translate(e){return this.constant-=e.dot(this.normal),this}equals(e){return e.normal.equals(this.normal)&&e.constant===this.constant}clone(){return new this.constructor().copy(this)}},cs=new wi,Iy=new Y(.5,.5),Pl=new _,oo=class{constructor(e=new Rn,t=new Rn,n=new Rn,r=new Rn,s=new Rn,o=new Rn){this.planes=[e,t,n,r,s,o]}set(e,t,n,r,s,o){let a=this.planes;return a[0].copy(e),a[1].copy(t),a[2].copy(n),a[3].copy(r),a[4].copy(s),a[5].copy(o),this}copy(e){let t=this.planes;for(let n=0;n<6;n++)t[n].copy(e.planes[n]);return this}setFromProjectionMatrix(e,t=Oi,n=!1){let r=this.planes,s=e.elements,o=s[0],a=s[1],l=s[2],c=s[3],h=s[4],d=s[5],u=s[6],f=s[7],p=s[8],x=s[9],g=s[10],m=s[11],y=s[12],S=s[13],v=s[14],A=s[15];if(r[0].setComponents(c-o,f-h,m-p,A-y).normalize(),r[1].setComponents(c+o,f+h,m+p,A+y).normalize(),r[2].setComponents(c+a,f+d,m+x,A+S).normalize(),r[3].setComponents(c-a,f-d,m-x,A-S).normalize(),n)r[4].setComponents(l,u,g,v).normalize(),r[5].setComponents(c-l,f-u,m-g,A-v).normalize();else if(r[4].setComponents(c-l,f-u,m-g,A-v).normalize(),t===Oi)r[5].setComponents(c+l,f+u,m+g,A+v).normalize();else if(t===no)r[5].setComponents(l,u,g,v).normalize();else throw new Error("THREE.Frustum.setFromProjectionMatrix(): Invalid coordinate system: "+t);return this}intersectsObject(e){if(e.boundingSphere!==void 0)e.boundingSphere===null&&e.computeBoundingSphere(),cs.copy(e.boundingSphere).applyMatrix4(e.matrixWorld);else{let t=e.geometry;t.boundingSphere===null&&t.computeBoundingSphere(),cs.copy(t.boundingSphere).applyMatrix4(e.matrixWorld)}return this.intersectsSphere(cs)}intersectsSprite(e){cs.center.set(0,0,0);let t=Iy.distanceTo(e.center);return cs.radius=.7071067811865476+t,cs.applyMatrix4(e.matrixWorld),this.intersectsSphere(cs)}intersectsSphere(e){let t=this.planes,n=e.center,r=-e.radius;for(let s=0;s<6;s++)if(t[s].distanceToPoint(n)<r)return!1;return!0}intersectsBox(e){let t=this.planes;for(let n=0;n<6;n++){let r=t[n];if(Pl.x=r.normal.x>0?e.max.x:e.min.x,Pl.y=r.normal.y>0?e.max.y:e.min.y,Pl.z=r.normal.z>0?e.max.z:e.min.z,r.distanceToPoint(Pl)<0)return!1}return!0}containsPoint(e){let t=this.planes;for(let n=0;n<6;n++)if(t[n].distanceToPoint(e)<0)return!1;return!0}clone(){return new this.constructor().copy(this)}};var nc=class extends fi{constructor(e){super(),this.isLineBasicMaterial=!0,this.type="LineBasicMaterial",this.color=new re(16777215),this.map=null,this.linewidth=1,this.linecap="round",this.linejoin="round",this.fog=!0,this.setValues(e)}copy(e){return super.copy(e),this.color.copy(e.color),this.map=e.map,this.linewidth=e.linewidth,this.linecap=e.linecap,this.linejoin=e.linejoin,this.fog=e.fog,this}},ic=new _,rc=new _,Lp=new Ve,Ko=new Fr,Ll=new wi,ju=new _,Ip=new _,sc=class extends fn{constructor(e=new Dt,t=new nc){super(),this.isLine=!0,this.type="Line",this.geometry=e,this.material=t,this.morphTargetDictionary=void 0,this.morphTargetInfluences=void 0,this.updateMorphTargets()}copy(e,t){return super.copy(e,t),this.material=Array.isArray(e.material)?e.material.slice():e.material,this.geometry=e.geometry,this}computeLineDistances(){let e=this.geometry;if(e.index===null){let t=e.attributes.position,n=[0];for(let r=1,s=t.count;r<s;r++)ic.fromBufferAttribute(t,r-1),rc.fromBufferAttribute(t,r),n[r]=n[r-1],n[r]+=ic.distanceTo(rc);e.setAttribute("lineDistance",new tt(n,1))}else Xe("Line.computeLineDistances(): Computation only possible with non-indexed BufferGeometry.");return this}raycast(e,t){let n=this.geometry,r=this.matrixWorld,s=e.params.Line.threshold,o=n.drawRange;if(n.boundingSphere===null&&n.computeBoundingSphere(),Ll.copy(n.boundingSphere),Ll.applyMatrix4(r),Ll.radius+=s,e.ray.intersectsSphere(Ll)===!1)return;Lp.copy(r).invert(),Ko.copy(e.ray).applyMatrix4(Lp);let a=s/((this.scale.x+this.scale.y+this.scale.z)/3),l=a*a,c=this.isLineSegments?2:1,h=n.index,u=n.attributes.position;if(h!==null){let f=Math.max(0,o.start),p=Math.min(h.count,o.start+o.count);for(let x=f,g=p-1;x<g;x+=c){let m=h.getX(x),y=h.getX(x+1),S=Il(this,e,Ko,l,m,y,x);S&&t.push(S)}if(this.isLineLoop){let x=h.getX(p-1),g=h.getX(f),m=Il(this,e,Ko,l,x,g,p-1);m&&t.push(m)}}else{let f=Math.max(0,o.start),p=Math.min(u.count,o.start+o.count);for(let x=f,g=p-1;x<g;x+=c){let m=Il(this,e,Ko,l,x,x+1,x);m&&t.push(m)}if(this.isLineLoop){let x=Il(this,e,Ko,l,p-1,f,p-1);x&&t.push(x)}}}updateMorphTargets(){let t=this.geometry.morphAttributes,n=Object.keys(t);if(n.length>0){let r=t[n[0]];if(r!==void 0){this.morphTargetInfluences=[],this.morphTargetDictionary={};for(let s=0,o=r.length;s<o;s++){let a=r[s].name||String(s);this.morphTargetInfluences.push(0),this.morphTargetDictionary[a]=s}}}}};function Il(i,e,t,n,r,s,o){let a=i.geometry.attributes.position;if(ic.fromBufferAttribute(a,r),rc.fromBufferAttribute(a,s),t.distanceSqToSegment(ic,rc,ju,Ip)>n)return;ju.applyMatrix4(i.matrixWorld);let c=e.ray.origin.distanceTo(ju);if(!(c<e.near||c>e.far))return{distance:c,point:Ip.clone().applyMatrix4(i.matrixWorld),index:o,face:null,faceIndex:null,barycoord:null,object:i}}var Dp=new _,Bp=new _,Hi=class extends sc{constructor(e,t){super(e,t),this.isLineSegments=!0,this.type="LineSegments"}computeLineDistances(){let e=this.geometry;if(e.index===null){let t=e.attributes.position,n=[];for(let r=0,s=t.count;r<s;r+=2)Dp.fromBufferAttribute(t,r),Bp.fromBufferAttribute(t,r+1),n[r]=r===0?0:n[r-1],n[r+1]=n[r]+Dp.distanceTo(Bp);e.setAttribute("lineDistance",new tt(n,1))}else Xe("LineSegments.computeLineDistances(): Computation only possible with non-indexed BufferGeometry.");return this}};var oc=class extends fi{constructor(e){super(),this.isPointsMaterial=!0,this.type="PointsMaterial",this.color=new re(16777215),this.map=null,this.alphaMap=null,this.size=1,this.sizeAttenuation=!0,this.fog=!0,this.setValues(e)}copy(e){return super.copy(e),this.color.copy(e.color),this.map=e.map,this.alphaMap=e.alphaMap,this.size=e.size,this.sizeAttenuation=e.sizeAttenuation,this.fog=e.fog,this}},Fp=new Ve,ad=new Fr,Dl=new wi,Bl=new _,zi=class extends fn{constructor(e=new Dt,t=new oc){super(),this.isPoints=!0,this.type="Points",this.geometry=e,this.material=t,this.morphTargetDictionary=void 0,this.morphTargetInfluences=void 0,this.updateMorphTargets()}copy(e,t){return super.copy(e,t),this.material=Array.isArray(e.material)?e.material.slice():e.material,this.geometry=e.geometry,this}raycast(e,t){let n=this.geometry,r=this.matrixWorld,s=e.params.Points.threshold,o=n.drawRange;if(n.boundingSphere===null&&n.computeBoundingSphere(),Dl.copy(n.boundingSphere),Dl.applyMatrix4(r),Dl.radius+=s,e.ray.intersectsSphere(Dl)===!1)return;Fp.copy(r).invert(),ad.copy(e.ray).applyMatrix4(Fp);let a=s/((this.scale.x+this.scale.y+this.scale.z)/3),l=a*a,c=n.index,d=n.attributes.position;if(c!==null){let u=Math.max(0,o.start),f=Math.min(c.count,o.start+o.count);for(let p=u,x=f;p<x;p++){let g=c.getX(p);Bl.fromBufferAttribute(d,g),Np(Bl,g,l,r,e,t,this)}}else{let u=Math.max(0,o.start),f=Math.min(d.count,o.start+o.count);for(let p=u,x=f;p<x;p++)Bl.fromBufferAttribute(d,p),Np(Bl,p,l,r,e,t,this)}}updateMorphTargets(){let t=this.geometry.morphAttributes,n=Object.keys(t);if(n.length>0){let r=t[n[0]];if(r!==void 0){this.morphTargetInfluences=[],this.morphTargetDictionary={};for(let s=0,o=r.length;s<o;s++){let a=r[s].name||String(s);this.morphTargetInfluences.push(0),this.morphTargetDictionary[a]=s}}}}};function Np(i,e,t,n,r,s,o){let a=ad.distanceSqToPoint(i);if(a<t){let l=new _;ad.closestPointToPoint(i,l),l.applyMatrix4(n);let c=r.ray.origin.distanceTo(l);if(c<r.near||c>r.far)return;s.push({distance:c,distanceToRay:Math.sqrt(a),point:l,index:e,face:null,faceIndex:null,barycoord:null,object:o})}}var aa=class extends Tn{constructor(e=[],t=Xr,n,r,s,o,a,l,c,h){super(e,t,n,r,s,o,a,l,c,h),this.isCubeTexture=!0,this.flipY=!1}get images(){return this.image}set images(e){this.image=e}},Qt=class extends Tn{constructor(e,t,n,r,s,o,a,l,c){super(e,t,n,r,s,o,a,l,c),this.isCanvasTexture=!0,this.needsUpdate=!0}};var ki=class extends Tn{constructor(e,t,n=vi,r,s,o,a=Zt,l=Zt,c,h=Qi,d=1){if(h!==Qi&&h!==Yr)throw new Error("THREE.DepthTexture: format must be either THREE.DepthFormat or THREE.DepthStencilFormat");let u={width:e,height:t,depth:d};super(u,r,s,o,a,l,h,n,c),this.isDepthTexture=!0,this.flipY=!1,this.generateMipmaps=!1,this.compareFunction=null}copy(e){return super.copy(e),this.source=new ro(Object.assign({},e.image)),this.compareFunction=e.compareFunction,this}toJSON(e){let t=super.toJSON(e);return this.compareFunction!==null&&(t.compareFunction=this.compareFunction),t}},ac=class extends ki{constructor(e,t=vi,n=Xr,r,s,o=Zt,a=Zt,l,c=Qi){let h={width:e,height:e,depth:1},d=[h,h,h,h,h,h];super(e,e,t,n,r,s,o,a,l,c),this.image=d,this.isCubeDepthTexture=!0,this.isCubeTexture=!0}get images(){return this.image}set images(e){this.image=e}},la=class extends Tn{constructor(e=null){super(),this.sourceTexture=e,this.isExternalTexture=!0}copy(e){return super.copy(e),this.sourceTexture=e.sourceTexture,this}},ri=class i extends Dt{constructor(e=1,t=1,n=1,r=1,s=1,o=1){super(),this.type="BoxGeometry",this.parameters={width:e,height:t,depth:n,widthSegments:r,heightSegments:s,depthSegments:o};let a=this;r=Math.floor(r),s=Math.floor(s),o=Math.floor(o);let l=[],c=[],h=[],d=[],u=0,f=0;p("z","y","x",-1,-1,n,t,e,o,s,0),p("z","y","x",1,-1,n,t,-e,o,s,1),p("x","z","y",1,1,e,n,t,r,o,2),p("x","z","y",1,-1,e,n,-t,r,o,3),p("x","y","z",1,-1,e,t,n,r,s,4),p("x","y","z",-1,-1,e,t,-n,r,s,5),this.setIndex(l),this.setAttribute("position",new tt(c,3)),this.setAttribute("normal",new tt(h,3)),this.setAttribute("uv",new tt(d,2));function p(x,g,m,y,S,v,A,T,R,b,w){let P=v/R,L=A/b,O=v/2,D=A/2,U=T/2,F=R+1,G=b+1,k=0,ee=0,K=new _;for(let pe=0;pe<G;pe++){let ue=pe*L-D;for(let Te=0;Te<F;Te++){let ht=Te*P-O;K[x]=ht*y,K[g]=ue*S,K[m]=U,c.push(K.x,K.y,K.z),K[x]=0,K[g]=0,K[m]=T>0?1:-1,h.push(K.x,K.y,K.z),d.push(Te/R),d.push(1-pe/b),k+=1}}for(let pe=0;pe<b;pe++)for(let ue=0;ue<R;ue++){let Te=u+ue+F*pe,ht=u+ue+F*(pe+1),Ft=u+(ue+1)+F*(pe+1),Ze=u+(ue+1)+F*pe;l.push(Te,ht,Ze),l.push(ht,Ft,Ze),ee+=6}a.addGroup(f,ee,w),f+=ee,u+=k}}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new i(e.width,e.height,e.depth,e.widthSegments,e.heightSegments,e.depthSegments)}};var ca=class i extends Dt{constructor(e=1,t=32,n=0,r=Math.PI*2){super(),this.type="CircleGeometry",this.parameters={radius:e,segments:t,thetaStart:n,thetaLength:r},t=Math.max(3,t);let s=[],o=[],a=[],l=[],c=new _,h=new Y;o.push(0,0,0),a.push(0,0,1),l.push(.5,.5);for(let d=0,u=3;d<=t;d++,u+=3){let f=n+d/t*r;c.x=e*Math.cos(f),c.y=e*Math.sin(f),o.push(c.x,c.y,c.z),a.push(0,0,1),h.x=(o[u]/e+1)/2,h.y=(o[u+1]/e+1)/2,l.push(h.x,h.y)}for(let d=1;d<=t;d++)s.push(d,d+1,0);this.setIndex(s),this.setAttribute("position",new tt(o,3)),this.setAttribute("normal",new tt(a,3)),this.setAttribute("uv",new tt(l,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new i(e.radius,e.segments,e.thetaStart,e.thetaLength)}},wt=class i extends Dt{constructor(e=1,t=1,n=1,r=32,s=1,o=!1,a=0,l=Math.PI*2){super(),this.type="CylinderGeometry",this.parameters={radiusTop:e,radiusBottom:t,height:n,radialSegments:r,heightSegments:s,openEnded:o,thetaStart:a,thetaLength:l};let c=this;r=Math.floor(r),s=Math.floor(s);let h=[],d=[],u=[],f=[],p=0,x=[],g=n/2,m=0;y(),o===!1&&(e>0&&S(!0),t>0&&S(!1)),this.setIndex(h),this.setAttribute("position",new tt(d,3)),this.setAttribute("normal",new tt(u,3)),this.setAttribute("uv",new tt(f,2));function y(){let v=new _,A=new _,T=0,R=(t-e)/n;for(let b=0;b<=s;b++){let w=[],P=b/s,L=P*(t-e)+e;for(let O=0;O<=r;O++){let D=O/r,U=D*l+a,F=Math.sin(U),G=Math.cos(U);A.x=L*F,A.y=-P*n+g,A.z=L*G,d.push(A.x,A.y,A.z),v.set(F,R,G).normalize(),u.push(v.x,v.y,v.z),f.push(D,1-P),w.push(p++)}x.push(w)}for(let b=0;b<r;b++)for(let w=0;w<s;w++){let P=x[w][b],L=x[w+1][b],O=x[w+1][b+1],D=x[w][b+1];(e>0||w!==0)&&(h.push(P,L,D),T+=3),(t>0||w!==s-1)&&(h.push(L,O,D),T+=3)}c.addGroup(m,T,0),m+=T}function S(v){let A=p,T=new Y,R=new _,b=0,w=v===!0?e:t,P=v===!0?1:-1;for(let O=1;O<=r;O++)d.push(0,g*P,0),u.push(0,P,0),f.push(.5,.5),p++;let L=p;for(let O=0;O<=r;O++){let U=O/r*l+a,F=Math.cos(U),G=Math.sin(U);R.x=w*G,R.y=g*P,R.z=w*F,d.push(R.x,R.y,R.z),u.push(0,P,0),T.x=F*.5+.5,T.y=G*.5*P+.5,f.push(T.x,T.y),p++}for(let O=0;O<r;O++){let D=A+O,U=L+O;v===!0?h.push(U,U+1,D):h.push(U+1,U,D),b+=3}c.addGroup(m,b,v===!0?1:2),m+=b}}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new i(e.radiusTop,e.radiusBottom,e.height,e.radialSegments,e.heightSegments,e.openEnded,e.thetaStart,e.thetaLength)}},Nr=class i extends wt{constructor(e=1,t=1,n=32,r=1,s=!1,o=0,a=Math.PI*2){super(0,e,t,n,r,s,o,a),this.type="ConeGeometry",this.parameters={radius:e,height:t,radialSegments:n,heightSegments:r,openEnded:s,thetaStart:o,thetaLength:a}}static fromJSON(e){return new i(e.radius,e.height,e.radialSegments,e.heightSegments,e.openEnded,e.thetaStart,e.thetaLength)}};var pi=class{constructor(){this.type="Curve",this.arcLengthDivisions=200,this.needsUpdate=!1,this.cacheArcLengths=null}getPoint(){Xe("Curve: .getPoint() not implemented.")}getPointAt(e,t){let n=this.getUtoTmapping(e);return this.getPoint(n,t)}getPoints(e=5){let t=[];for(let n=0;n<=e;n++)t.push(this.getPoint(n/e));return t}getSpacedPoints(e=5){let t=[];for(let n=0;n<=e;n++)t.push(this.getPointAt(n/e));return t}getLength(){let e=this.getLengths();return e[e.length-1]}getLengths(e=this.arcLengthDivisions){if(this.cacheArcLengths&&this.cacheArcLengths.length===e+1&&!this.needsUpdate)return this.cacheArcLengths;this.needsUpdate=!1;let t=[],n,r=this.getPoint(0),s=0;t.push(0);for(let o=1;o<=e;o++)n=this.getPoint(o/e),s+=n.distanceTo(r),t.push(s),r=n;return this.cacheArcLengths=t,t}updateArcLengths(){this.needsUpdate=!0,this.getLengths()}getUtoTmapping(e,t=null){let n=this.getLengths(),r=0,s=n.length,o;t?o=t:o=e*n[s-1];let a=0,l=s-1,c;for(;a<=l;)if(r=Math.floor(a+(l-a)/2),c=n[r]-o,c<0)a=r+1;else if(c>0)l=r-1;else{l=r;break}if(r=l,n[r]===o)return r/(s-1);let h=n[r],u=n[r+1]-h,f=(o-h)/u;return(r+f)/(s-1)}getTangent(e,t){let r=e-1e-4,s=e+1e-4;r<0&&(r=0),s>1&&(s=1);let o=this.getPoint(r),a=this.getPoint(s),l=t||(o.isVector2?new Y:new _);return l.copy(a).sub(o).normalize(),l}getTangentAt(e,t){let n=this.getUtoTmapping(e);return this.getTangent(n,t)}computeFrenetFrames(e,t=!1){let n=new _,r=[],s=[],o=[],a=new _,l=new Ve;for(let f=0;f<=e;f++){let p=f/e;r[f]=this.getTangentAt(p,new _)}s[0]=new _,o[0]=new _;let c=Number.MAX_VALUE,h=Math.abs(r[0].x),d=Math.abs(r[0].y),u=Math.abs(r[0].z);h<=c&&(c=h,n.set(1,0,0)),d<=c&&(c=d,n.set(0,1,0)),u<=c&&n.set(0,0,1),a.crossVectors(r[0],n).normalize(),s[0].crossVectors(r[0],a),o[0].crossVectors(r[0],s[0]);for(let f=1;f<=e;f++){if(s[f]=s[f-1].clone(),o[f]=o[f-1].clone(),a.crossVectors(r[f-1],r[f]),a.length()>Number.EPSILON){a.normalize();let p=Math.acos(vt(r[f-1].dot(r[f]),-1,1));s[f].applyMatrix4(l.makeRotationAxis(a,p))}o[f].crossVectors(r[f],s[f])}if(t===!0){let f=Math.acos(vt(s[0].dot(s[e]),-1,1));f/=e,r[0].dot(a.crossVectors(s[0],s[e]))>0&&(f=-f);for(let p=1;p<=e;p++)s[p].applyMatrix4(l.makeRotationAxis(r[p],f*p)),o[p].crossVectors(r[p],s[p])}return{tangents:r,normals:s,binormals:o}}clone(){return new this.constructor().copy(this)}copy(e){return this.arcLengthDivisions=e.arcLengthDivisions,this}toJSON(){let e={metadata:{version:4.7,type:"Curve",generator:"Curve.toJSON"}};return e.arcLengthDivisions=this.arcLengthDivisions,e.type=this.type,e}fromJSON(e){return this.arcLengthDivisions=e.arcLengthDivisions,this}},ao=class extends pi{constructor(e=0,t=0,n=1,r=1,s=0,o=Math.PI*2,a=!1,l=0){super(),this.isEllipseCurve=!0,this.type="EllipseCurve",this.aX=e,this.aY=t,this.xRadius=n,this.yRadius=r,this.aStartAngle=s,this.aEndAngle=o,this.aClockwise=a,this.aRotation=l}getPoint(e,t=new Y){let n=t,r=Math.PI*2,s=this.aEndAngle-this.aStartAngle,o=Math.abs(s)<Number.EPSILON;for(;s<0;)s+=r;for(;s>r;)s-=r;s<Number.EPSILON&&(o?s=0:s=r),this.aClockwise===!0&&!o&&(s===r?s=-r:s=s-r);let a=this.aStartAngle+e*s,l=this.aX+this.xRadius*Math.cos(a),c=this.aY+this.yRadius*Math.sin(a);if(this.aRotation!==0){let h=Math.cos(this.aRotation),d=Math.sin(this.aRotation),u=l-this.aX,f=c-this.aY;l=u*h-f*d+this.aX,c=u*d+f*h+this.aY}return n.set(l,c)}copy(e){return super.copy(e),this.aX=e.aX,this.aY=e.aY,this.xRadius=e.xRadius,this.yRadius=e.yRadius,this.aStartAngle=e.aStartAngle,this.aEndAngle=e.aEndAngle,this.aClockwise=e.aClockwise,this.aRotation=e.aRotation,this}toJSON(){let e=super.toJSON();return e.aX=this.aX,e.aY=this.aY,e.xRadius=this.xRadius,e.yRadius=this.yRadius,e.aStartAngle=this.aStartAngle,e.aEndAngle=this.aEndAngle,e.aClockwise=this.aClockwise,e.aRotation=this.aRotation,e}fromJSON(e){return super.fromJSON(e),this.aX=e.aX,this.aY=e.aY,this.xRadius=e.xRadius,this.yRadius=e.yRadius,this.aStartAngle=e.aStartAngle,this.aEndAngle=e.aEndAngle,this.aClockwise=e.aClockwise,this.aRotation=e.aRotation,this}},lc=class extends ao{constructor(e,t,n,r,s,o){super(e,t,n,n,r,s,o),this.isArcCurve=!0,this.type="ArcCurve"}};function Od(){let i=0,e=0,t=0,n=0;function r(s,o,a,l){i=s,e=a,t=-3*s+3*o-2*a-l,n=2*s-2*o+a+l}return{initCatmullRom:function(s,o,a,l,c){r(o,a,c*(a-s),c*(l-o))},initNonuniformCatmullRom:function(s,o,a,l,c,h,d){let u=(o-s)/c-(a-s)/(c+h)+(a-o)/h,f=(a-o)/h-(l-o)/(h+d)+(l-a)/d;u*=h,f*=h,r(o,a,u,f)},calc:function(s){let o=s*s,a=o*s;return i+e*s+t*o+n*a}}}var Op=new _,Up=new _,Ju=new Od,Qu=new Od,$u=new Od,lo=class extends pi{constructor(e=[],t=!1,n="centripetal",r=.5){super(),this.isCatmullRomCurve3=!0,this.type="CatmullRomCurve3",this.points=e,this.closed=t,this.curveType=n,this.tension=r}getPoint(e,t=new _){let n=t,r=this.points,s=r.length,o=(s-(this.closed?0:1))*e,a=Math.floor(o),l=o-a;this.closed?a+=a>0?0:(Math.floor(Math.abs(a)/s)+1)*s:l===0&&a===s-1&&(a=s-2,l=1);let c,h;this.closed||a>0?c=r[(a-1)%s]:(Up.subVectors(r[0],r[1]).add(r[0]),c=Up);let d=r[a%s],u=r[(a+1)%s];if(this.closed||a+2<s?h=r[(a+2)%s]:(Op.subVectors(r[s-1],r[s-2]).add(r[s-1]),h=Op),this.curveType==="centripetal"||this.curveType==="chordal"){let f=this.curveType==="chordal"?.5:.25,p=Math.pow(c.distanceToSquared(d),f),x=Math.pow(d.distanceToSquared(u),f),g=Math.pow(u.distanceToSquared(h),f);x<1e-4&&(x=1),p<1e-4&&(p=x),g<1e-4&&(g=x),Ju.initNonuniformCatmullRom(c.x,d.x,u.x,h.x,p,x,g),Qu.initNonuniformCatmullRom(c.y,d.y,u.y,h.y,p,x,g),$u.initNonuniformCatmullRom(c.z,d.z,u.z,h.z,p,x,g)}else this.curveType==="catmullrom"&&(Ju.initCatmullRom(c.x,d.x,u.x,h.x,this.tension),Qu.initCatmullRom(c.y,d.y,u.y,h.y,this.tension),$u.initCatmullRom(c.z,d.z,u.z,h.z,this.tension));return n.set(Ju.calc(l),Qu.calc(l),$u.calc(l)),n}copy(e){super.copy(e),this.points=[];for(let t=0,n=e.points.length;t<n;t++){let r=e.points[t];this.points.push(r.clone())}return this.closed=e.closed,this.curveType=e.curveType,this.tension=e.tension,this}toJSON(){let e=super.toJSON();e.points=[];for(let t=0,n=this.points.length;t<n;t++){let r=this.points[t];e.points.push(r.toArray())}return e.closed=this.closed,e.curveType=this.curveType,e.tension=this.tension,e}fromJSON(e){super.fromJSON(e),this.points=[];for(let t=0,n=e.points.length;t<n;t++){let r=e.points[t];this.points.push(new _().fromArray(r))}return this.closed=e.closed,this.curveType=e.curveType,this.tension=e.tension,this}};function Hp(i,e,t,n,r){let s=(n-e)*.5,o=(r-t)*.5,a=i*i,l=i*a;return(2*t-2*n+s+o)*l+(-3*t+3*n-2*s-o)*a+s*i+t}function Dy(i,e){let t=1-i;return t*t*e}function By(i,e){return 2*(1-i)*i*e}function Fy(i,e){return i*i*e}function Jo(i,e,t,n){return Dy(i,e)+By(i,t)+Fy(i,n)}function Ny(i,e){let t=1-i;return t*t*t*e}function Oy(i,e){let t=1-i;return 3*t*t*i*e}function Uy(i,e){return 3*(1-i)*i*i*e}function Hy(i,e){return i*i*i*e}function Qo(i,e,t,n,r){return Ny(i,e)+Oy(i,t)+Uy(i,n)+Hy(i,r)}var ha=class extends pi{constructor(e=new Y,t=new Y,n=new Y,r=new Y){super(),this.isCubicBezierCurve=!0,this.type="CubicBezierCurve",this.v0=e,this.v1=t,this.v2=n,this.v3=r}getPoint(e,t=new Y){let n=t,r=this.v0,s=this.v1,o=this.v2,a=this.v3;return n.set(Qo(e,r.x,s.x,o.x,a.x),Qo(e,r.y,s.y,o.y,a.y)),n}copy(e){return super.copy(e),this.v0.copy(e.v0),this.v1.copy(e.v1),this.v2.copy(e.v2),this.v3.copy(e.v3),this}toJSON(){let e=super.toJSON();return e.v0=this.v0.toArray(),e.v1=this.v1.toArray(),e.v2=this.v2.toArray(),e.v3=this.v3.toArray(),e}fromJSON(e){return super.fromJSON(e),this.v0.fromArray(e.v0),this.v1.fromArray(e.v1),this.v2.fromArray(e.v2),this.v3.fromArray(e.v3),this}},cc=class extends pi{constructor(e=new _,t=new _,n=new _,r=new _){super(),this.isCubicBezierCurve3=!0,this.type="CubicBezierCurve3",this.v0=e,this.v1=t,this.v2=n,this.v3=r}getPoint(e,t=new _){let n=t,r=this.v0,s=this.v1,o=this.v2,a=this.v3;return n.set(Qo(e,r.x,s.x,o.x,a.x),Qo(e,r.y,s.y,o.y,a.y),Qo(e,r.z,s.z,o.z,a.z)),n}copy(e){return super.copy(e),this.v0.copy(e.v0),this.v1.copy(e.v1),this.v2.copy(e.v2),this.v3.copy(e.v3),this}toJSON(){let e=super.toJSON();return e.v0=this.v0.toArray(),e.v1=this.v1.toArray(),e.v2=this.v2.toArray(),e.v3=this.v3.toArray(),e}fromJSON(e){return super.fromJSON(e),this.v0.fromArray(e.v0),this.v1.fromArray(e.v1),this.v2.fromArray(e.v2),this.v3.fromArray(e.v3),this}},ua=class extends pi{constructor(e=new Y,t=new Y){super(),this.isLineCurve=!0,this.type="LineCurve",this.v1=e,this.v2=t}getPoint(e,t=new Y){let n=t;return e===1?n.copy(this.v2):(n.copy(this.v2).sub(this.v1),n.multiplyScalar(e).add(this.v1)),n}getPointAt(e,t){return this.getPoint(e,t)}getTangent(e,t=new Y){return t.subVectors(this.v2,this.v1).normalize()}getTangentAt(e,t){return this.getTangent(e,t)}copy(e){return super.copy(e),this.v1.copy(e.v1),this.v2.copy(e.v2),this}toJSON(){let e=super.toJSON();return e.v1=this.v1.toArray(),e.v2=this.v2.toArray(),e}fromJSON(e){return super.fromJSON(e),this.v1.fromArray(e.v1),this.v2.fromArray(e.v2),this}},hc=class extends pi{constructor(e=new _,t=new _){super(),this.isLineCurve3=!0,this.type="LineCurve3",this.v1=e,this.v2=t}getPoint(e,t=new _){let n=t;return e===1?n.copy(this.v2):(n.copy(this.v2).sub(this.v1),n.multiplyScalar(e).add(this.v1)),n}getPointAt(e,t){return this.getPoint(e,t)}getTangent(e,t=new _){return t.subVectors(this.v2,this.v1).normalize()}getTangentAt(e,t){return this.getTangent(e,t)}copy(e){return super.copy(e),this.v1.copy(e.v1),this.v2.copy(e.v2),this}toJSON(){let e=super.toJSON();return e.v1=this.v1.toArray(),e.v2=this.v2.toArray(),e}fromJSON(e){return super.fromJSON(e),this.v1.fromArray(e.v1),this.v2.fromArray(e.v2),this}},da=class extends pi{constructor(e=new Y,t=new Y,n=new Y){super(),this.isQuadraticBezierCurve=!0,this.type="QuadraticBezierCurve",this.v0=e,this.v1=t,this.v2=n}getPoint(e,t=new Y){let n=t,r=this.v0,s=this.v1,o=this.v2;return n.set(Jo(e,r.x,s.x,o.x),Jo(e,r.y,s.y,o.y)),n}copy(e){return super.copy(e),this.v0.copy(e.v0),this.v1.copy(e.v1),this.v2.copy(e.v2),this}toJSON(){let e=super.toJSON();return e.v0=this.v0.toArray(),e.v1=this.v1.toArray(),e.v2=this.v2.toArray(),e}fromJSON(e){return super.fromJSON(e),this.v0.fromArray(e.v0),this.v1.fromArray(e.v1),this.v2.fromArray(e.v2),this}},fa=class extends pi{constructor(e=new _,t=new _,n=new _){super(),this.isQuadraticBezierCurve3=!0,this.type="QuadraticBezierCurve3",this.v0=e,this.v1=t,this.v2=n}getPoint(e,t=new _){let n=t,r=this.v0,s=this.v1,o=this.v2;return n.set(Jo(e,r.x,s.x,o.x),Jo(e,r.y,s.y,o.y),Jo(e,r.z,s.z,o.z)),n}copy(e){return super.copy(e),this.v0.copy(e.v0),this.v1.copy(e.v1),this.v2.copy(e.v2),this}toJSON(){let e=super.toJSON();return e.v0=this.v0.toArray(),e.v1=this.v1.toArray(),e.v2=this.v2.toArray(),e}fromJSON(e){return super.fromJSON(e),this.v0.fromArray(e.v0),this.v1.fromArray(e.v1),this.v2.fromArray(e.v2),this}},pa=class extends pi{constructor(e=[]){super(),this.isSplineCurve=!0,this.type="SplineCurve",this.points=e}getPoint(e,t=new Y){let n=t,r=this.points,s=(r.length-1)*e,o=Math.floor(s),a=s-o,l=r[o===0?o:o-1],c=r[o],h=r[o>r.length-2?r.length-1:o+1],d=r[o>r.length-3?r.length-1:o+2];return n.set(Hp(a,l.x,c.x,h.x,d.x),Hp(a,l.y,c.y,h.y,d.y)),n}copy(e){super.copy(e),this.points=[];for(let t=0,n=e.points.length;t<n;t++){let r=e.points[t];this.points.push(r.clone())}return this}toJSON(){let e=super.toJSON();e.points=[];for(let t=0,n=this.points.length;t<n;t++){let r=this.points[t];e.points.push(r.toArray())}return e}fromJSON(e){super.fromJSON(e),this.points=[];for(let t=0,n=e.points.length;t<n;t++){let r=e.points[t];this.points.push(new Y().fromArray(r))}return this}},uc=Object.freeze({__proto__:null,ArcCurve:lc,CatmullRomCurve3:lo,CubicBezierCurve:ha,CubicBezierCurve3:cc,EllipseCurve:ao,LineCurve:ua,LineCurve3:hc,QuadraticBezierCurve:da,QuadraticBezierCurve3:fa,SplineCurve:pa}),dc=class extends pi{constructor(){super(),this.type="CurvePath",this.curves=[],this.autoClose=!1}add(e){this.curves.push(e)}closePath(){let e=this.curves[0].getPoint(0),t=this.curves[this.curves.length-1].getPoint(1);if(!e.equals(t)){let n=e.isVector2===!0?"LineCurve":"LineCurve3";this.curves.push(new uc[n](t,e))}return this}getPoint(e,t){let n=e*this.getLength(),r=this.getCurveLengths(),s=0;for(;s<r.length;){if(r[s]>=n){let o=r[s]-n,a=this.curves[s],l=a.getLength(),c=l===0?0:1-o/l;return a.getPointAt(c,t)}s++}return null}getLength(){let e=this.getCurveLengths();return e[e.length-1]}updateArcLengths(){this.needsUpdate=!0,this.cacheLengths=null,this.getCurveLengths()}getCurveLengths(){if(this.cacheLengths&&this.cacheLengths.length===this.curves.length)return this.cacheLengths;let e=[],t=0;for(let n=0,r=this.curves.length;n<r;n++)t+=this.curves[n].getLength(),e.push(t);return this.cacheLengths=e,e}getSpacedPoints(e=40){let t=[];for(let n=0;n<=e;n++)t.push(this.getPoint(n/e));return this.autoClose&&t.push(t[0]),t}getPoints(e=12){let t=[],n;for(let r=0,s=this.curves;r<s.length;r++){let o=s[r],a=o.isEllipseCurve?e*2:o.isLineCurve||o.isLineCurve3?1:o.isSplineCurve?e*o.points.length:e,l=o.getPoints(a);for(let c=0;c<l.length;c++){let h=l[c];n&&n.equals(h)||(t.push(h),n=h)}}return this.autoClose&&t.length>1&&!t[t.length-1].equals(t[0])&&t.push(t[0]),t}copy(e){super.copy(e),this.curves=[];for(let t=0,n=e.curves.length;t<n;t++){let r=e.curves[t];this.curves.push(r.clone())}return this.autoClose=e.autoClose,this}toJSON(){let e=super.toJSON();e.autoClose=this.autoClose,e.curves=[];for(let t=0,n=this.curves.length;t<n;t++){let r=this.curves[t];e.curves.push(r.toJSON())}return e}fromJSON(e){super.fromJSON(e),this.autoClose=e.autoClose,this.curves=[];for(let t=0,n=e.curves.length;t<n;t++){let r=e.curves[t];this.curves.push(new uc[r.type]().fromJSON(r))}return this}},ma=class extends dc{constructor(e){super(),this.type="Path",this.currentPoint=new Y,e&&this.setFromPoints(e)}setFromPoints(e){this.moveTo(e[0].x,e[0].y);for(let t=1,n=e.length;t<n;t++)this.lineTo(e[t].x,e[t].y);return this}moveTo(e,t){return this.currentPoint.set(e,t),this}lineTo(e,t){let n=new ua(this.currentPoint.clone(),new Y(e,t));return this.curves.push(n),this.currentPoint.set(e,t),this}quadraticCurveTo(e,t,n,r){let s=new da(this.currentPoint.clone(),new Y(e,t),new Y(n,r));return this.curves.push(s),this.currentPoint.set(n,r),this}bezierCurveTo(e,t,n,r,s,o){let a=new ha(this.currentPoint.clone(),new Y(e,t),new Y(n,r),new Y(s,o));return this.curves.push(a),this.currentPoint.set(s,o),this}splineThru(e){let t=[this.currentPoint.clone()].concat(e),n=new pa(t);return this.curves.push(n),this.currentPoint.copy(e[e.length-1]),this}arc(e,t,n,r,s,o){let a=this.currentPoint.x,l=this.currentPoint.y;return this.absarc(e+a,t+l,n,r,s,o),this}absarc(e,t,n,r,s,o){return this.absellipse(e,t,n,n,r,s,o),this}ellipse(e,t,n,r,s,o,a,l){let c=this.currentPoint.x,h=this.currentPoint.y;return this.absellipse(e+c,t+h,n,r,s,o,a,l),this}absellipse(e,t,n,r,s,o,a,l){let c=new ao(e,t,n,r,s,o,a,l);if(this.curves.length>0){let d=c.getPoint(0);d.equals(this.currentPoint)||this.lineTo(d.x,d.y)}this.curves.push(c);let h=c.getPoint(1);return this.currentPoint.copy(h),this}copy(e){return super.copy(e),this.currentPoint.copy(e.currentPoint),this}toJSON(){let e=super.toJSON();return e.currentPoint=this.currentPoint.toArray(),e}fromJSON(e){return super.fromJSON(e),this.currentPoint.fromArray(e.currentPoint),this}},mi=class extends ma{constructor(e){super(e),this.uuid=Ms(),this.type="Shape",this.holes=[]}getPointsHoles(e){let t=[];for(let n=0,r=this.holes.length;n<r;n++)t[n]=this.holes[n].getPoints(e);return t}extractPoints(e){return{shape:this.getPoints(e),holes:this.getPointsHoles(e)}}copy(e){super.copy(e),this.holes=[];for(let t=0,n=e.holes.length;t<n;t++){let r=e.holes[t];this.holes.push(r.clone())}return this}toJSON(){let e=super.toJSON();e.uuid=this.uuid,e.holes=[];for(let t=0,n=this.holes.length;t<n;t++){let r=this.holes[t];e.holes.push(r.toJSON())}return e}fromJSON(e){super.fromJSON(e),this.uuid=e.uuid,this.holes=[];for(let t=0,n=e.holes.length;t<n;t++){let r=e.holes[t];this.holes.push(new ma().fromJSON(r))}return this}};function zy(i,e,t=2){let n=e&&e.length,r=n?e[0]*t:i.length,s=Lm(i,0,r,t,!0),o=[];if(!s||s.next===s.prev)return o;let a,l,c;if(n&&(s=Xy(i,e,s,t)),i.length>80*t){a=i[0],l=i[1];let h=a,d=l;for(let u=t;u<r;u+=t){let f=i[u],p=i[u+1];f<a&&(a=f),p<l&&(l=p),f>h&&(h=f),p>d&&(d=p)}c=Math.max(h-a,d-l),c=c!==0?32767/c:0}return ga(s,o,t,a,l,c,0),o}function Lm(i,e,t,n,r){let s;if(r===nb(i,e,t,n)>0)for(let o=e;o<t;o+=n)s=zp(o/n|0,i[o],i[o+1],s);else for(let o=t-n;o>=e;o-=n)s=zp(o/n|0,i[o],i[o+1],s);return s&&co(s,s.next)&&(va(s),s=s.next),s}function ms(i,e){if(!i)return i;e||(e=i);let t=i,n;do if(n=!1,!t.steiner&&(co(t,t.next)||Jt(t.prev,t,t.next)===0)){if(va(t),t=e=t.prev,t===t.next)break;n=!0}else t=t.next;while(n||t!==e);return e}function ga(i,e,t,n,r,s,o){if(!i)return;!o&&s&&jy(i,n,r,s);let a=i;for(;i.prev!==i.next;){let l=i.prev,c=i.next;if(s?Gy(i,n,r,s):ky(i)){e.push(l.i,i.i,c.i),va(i),i=c.next,a=c.next;continue}if(i=c,i===a){o?o===1?(i=Vy(ms(i),e),ga(i,e,t,n,r,s,2)):o===2&&Wy(i,e,t,n,r,s):ga(ms(i),e,t,n,r,s,1);break}}}function ky(i){let e=i.prev,t=i,n=i.next;if(Jt(e,t,n)>=0)return!1;let r=e.x,s=t.x,o=n.x,a=e.y,l=t.y,c=n.y,h=Math.min(r,s,o),d=Math.min(a,l,c),u=Math.max(r,s,o),f=Math.max(a,l,c),p=n.next;for(;p!==e;){if(p.x>=h&&p.x<=u&&p.y>=d&&p.y<=f&&qo(r,a,s,l,o,c,p.x,p.y)&&Jt(p.prev,p,p.next)>=0)return!1;p=p.next}return!0}function Gy(i,e,t,n){let r=i.prev,s=i,o=i.next;if(Jt(r,s,o)>=0)return!1;let a=r.x,l=s.x,c=o.x,h=r.y,d=s.y,u=o.y,f=Math.min(a,l,c),p=Math.min(h,d,u),x=Math.max(a,l,c),g=Math.max(h,d,u),m=ld(f,p,e,t,n),y=ld(x,g,e,t,n),S=i.prevZ,v=i.nextZ;for(;S&&S.z>=m&&v&&v.z<=y;){if(S.x>=f&&S.x<=x&&S.y>=p&&S.y<=g&&S!==r&&S!==o&&qo(a,h,l,d,c,u,S.x,S.y)&&Jt(S.prev,S,S.next)>=0||(S=S.prevZ,v.x>=f&&v.x<=x&&v.y>=p&&v.y<=g&&v!==r&&v!==o&&qo(a,h,l,d,c,u,v.x,v.y)&&Jt(v.prev,v,v.next)>=0))return!1;v=v.nextZ}for(;S&&S.z>=m;){if(S.x>=f&&S.x<=x&&S.y>=p&&S.y<=g&&S!==r&&S!==o&&qo(a,h,l,d,c,u,S.x,S.y)&&Jt(S.prev,S,S.next)>=0)return!1;S=S.prevZ}for(;v&&v.z<=y;){if(v.x>=f&&v.x<=x&&v.y>=p&&v.y<=g&&v!==r&&v!==o&&qo(a,h,l,d,c,u,v.x,v.y)&&Jt(v.prev,v,v.next)>=0)return!1;v=v.nextZ}return!0}function Vy(i,e){let t=i;do{let n=t.prev,r=t.next.next;!co(n,r)&&Dm(n,t,t.next,r)&&xa(n,r)&&xa(r,n)&&(e.push(n.i,t.i,r.i),va(t),va(t.next),t=i=r),t=t.next}while(t!==i);return ms(t)}function Wy(i,e,t,n,r,s){let o=i;do{let a=o.next.next;for(;a!==o.prev;){if(o.i!==a.i&&$y(o,a)){let l=Bm(o,a);o=ms(o,o.next),l=ms(l,l.next),ga(o,e,t,n,r,s,0),ga(l,e,t,n,r,s,0);return}a=a.next}o=o.next}while(o!==i)}function Xy(i,e,t,n){let r=[];for(let s=0,o=e.length;s<o;s++){let a=e[s]*n,l=s<o-1?e[s+1]*n:i.length,c=Lm(i,a,l,n,!1);c===c.next&&(c.steiner=!0),r.push(Qy(c))}r.sort(Yy);for(let s=0;s<r.length;s++)t=Ky(r[s],t);return t}function Yy(i,e){let t=i.x-e.x;if(t===0&&(t=i.y-e.y,t===0)){let n=(i.next.y-i.y)/(i.next.x-i.x),r=(e.next.y-e.y)/(e.next.x-e.x);t=n-r}return t}function Ky(i,e){let t=qy(i,e);if(!t)return e;let n=Bm(t,i);return ms(n,n.next),ms(t,t.next)}function qy(i,e){let t=e,n=i.x,r=i.y,s=-1/0,o;if(co(i,t))return t;do{if(co(i,t.next))return t.next;if(r<=t.y&&r>=t.next.y&&t.next.y!==t.y){let d=t.x+(r-t.y)*(t.next.x-t.x)/(t.next.y-t.y);if(d<=n&&d>s&&(s=d,o=t.x<t.next.x?t:t.next,d===n))return o}t=t.next}while(t!==e);if(!o)return null;let a=o,l=o.x,c=o.y,h=1/0;t=o;do{if(n>=t.x&&t.x>=l&&n!==t.x&&Im(r<c?n:s,r,l,c,r<c?s:n,r,t.x,t.y)){let d=Math.abs(r-t.y)/(n-t.x);xa(t,i)&&(d<h||d===h&&(t.x>o.x||t.x===o.x&&Zy(o,t)))&&(o=t,h=d)}t=t.next}while(t!==a);return o}function Zy(i,e){return Jt(i.prev,i,e.prev)<0&&Jt(e.next,i,i.next)<0}function jy(i,e,t,n){let r=i;do r.z===0&&(r.z=ld(r.x,r.y,e,t,n)),r.prevZ=r.prev,r.nextZ=r.next,r=r.next;while(r!==i);r.prevZ.nextZ=null,r.prevZ=null,Jy(r)}function Jy(i){let e,t=1;do{let n=i,r;i=null;let s=null;for(e=0;n;){e++;let o=n,a=0;for(let c=0;c<t&&(a++,o=o.nextZ,!!o);c++);let l=t;for(;a>0||l>0&&o;)a!==0&&(l===0||!o||n.z<=o.z)?(r=n,n=n.nextZ,a--):(r=o,o=o.nextZ,l--),s?s.nextZ=r:i=r,r.prevZ=s,s=r;n=o}s.nextZ=null,t*=2}while(e>1);return i}function ld(i,e,t,n,r){return i=(i-t)*r|0,e=(e-n)*r|0,i=(i|i<<8)&16711935,i=(i|i<<4)&252645135,i=(i|i<<2)&858993459,i=(i|i<<1)&1431655765,e=(e|e<<8)&16711935,e=(e|e<<4)&252645135,e=(e|e<<2)&858993459,e=(e|e<<1)&1431655765,i|e<<1}function Qy(i){let e=i,t=i;do(e.x<t.x||e.x===t.x&&e.y<t.y)&&(t=e),e=e.next;while(e!==i);return t}function Im(i,e,t,n,r,s,o,a){return(r-o)*(e-a)>=(i-o)*(s-a)&&(i-o)*(n-a)>=(t-o)*(e-a)&&(t-o)*(s-a)>=(r-o)*(n-a)}function qo(i,e,t,n,r,s,o,a){return!(i===o&&e===a)&&Im(i,e,t,n,r,s,o,a)}function $y(i,e){return i.next.i!==e.i&&i.prev.i!==e.i&&!eb(i,e)&&(xa(i,e)&&xa(e,i)&&tb(i,e)&&(Jt(i.prev,i,e.prev)||Jt(i,e.prev,e))||co(i,e)&&Jt(i.prev,i,i.next)>0&&Jt(e.prev,e,e.next)>0)}function Jt(i,e,t){return(e.y-i.y)*(t.x-e.x)-(e.x-i.x)*(t.y-e.y)}function co(i,e){return i.x===e.x&&i.y===e.y}function Dm(i,e,t,n){let r=Nl(Jt(i,e,t)),s=Nl(Jt(i,e,n)),o=Nl(Jt(t,n,i)),a=Nl(Jt(t,n,e));return!!(r!==s&&o!==a||r===0&&Fl(i,t,e)||s===0&&Fl(i,n,e)||o===0&&Fl(t,i,n)||a===0&&Fl(t,e,n))}function Fl(i,e,t){return e.x<=Math.max(i.x,t.x)&&e.x>=Math.min(i.x,t.x)&&e.y<=Math.max(i.y,t.y)&&e.y>=Math.min(i.y,t.y)}function Nl(i){return i>0?1:i<0?-1:0}function eb(i,e){let t=i;do{if(t.i!==i.i&&t.next.i!==i.i&&t.i!==e.i&&t.next.i!==e.i&&Dm(t,t.next,i,e))return!0;t=t.next}while(t!==i);return!1}function xa(i,e){return Jt(i.prev,i,i.next)<0?Jt(i,e,i.next)>=0&&Jt(i,i.prev,e)>=0:Jt(i,e,i.prev)<0||Jt(i,i.next,e)<0}function tb(i,e){let t=i,n=!1,r=(i.x+e.x)/2,s=(i.y+e.y)/2;do t.y>s!=t.next.y>s&&t.next.y!==t.y&&r<(t.next.x-t.x)*(s-t.y)/(t.next.y-t.y)+t.x&&(n=!n),t=t.next;while(t!==i);return n}function Bm(i,e){let t=cd(i.i,i.x,i.y),n=cd(e.i,e.x,e.y),r=i.next,s=e.prev;return i.next=e,e.prev=i,t.next=r,r.prev=t,n.next=t,t.prev=n,s.next=n,n.prev=s,n}function zp(i,e,t,n){let r=cd(i,e,t);return n?(r.next=n.next,r.prev=n,n.next.prev=r,n.next=r):(r.prev=r,r.next=r),r}function va(i){i.next.prev=i.prev,i.prev.next=i.next,i.prevZ&&(i.prevZ.nextZ=i.nextZ),i.nextZ&&(i.nextZ.prevZ=i.prevZ)}function cd(i,e,t){return{i,x:e,y:t,prev:null,next:null,z:0,prevZ:null,nextZ:null,steiner:!1}}function nb(i,e,t,n){let r=0;for(let s=e,o=t-n;s<t;s+=n)r+=(i[o]-i[s])*(i[s+1]+i[o+1]),o=s;return r}var hd=class{static triangulate(e,t,n=2){return zy(e,t,n)}},Ji=class i{static area(e){let t=e.length,n=0;for(let r=t-1,s=0;s<t;r=s++)n+=e[r].x*e[s].y-e[s].x*e[r].y;return n*.5}static isClockWise(e){return i.area(e)<0}static triangulateShape(e,t){let n=[],r=[],s=[];kp(e),Gp(n,e);let o=e.length;t.forEach(kp);for(let l=0;l<t.length;l++)r.push(o),o+=t[l].length,Gp(n,t[l]);let a=hd.triangulate(n,r);for(let l=0;l<a.length;l+=3)s.push(a.slice(l,l+3));return s}};function kp(i){let e=i.length;e>2&&i[e-1].equals(i[0])&&i.pop()}function Gp(i,e){for(let t=0;t<e.length;t++)i.push(e[t].x),i.push(e[t].y)}var mr=class i extends Dt{constructor(e=new mi([new Y(.5,.5),new Y(-.5,.5),new Y(-.5,-.5),new Y(.5,-.5)]),t={}){super(),this.type="ExtrudeGeometry",this.parameters={shapes:e,options:t},e=Array.isArray(e)?e:[e];let n=this,r=[],s=[];for(let a=0,l=e.length;a<l;a++){let c=e[a];o(c)}this.setAttribute("position",new tt(r,3)),this.setAttribute("uv",new tt(s,2)),this.computeVertexNormals();function o(a){let l=[],c=t.curveSegments!==void 0?t.curveSegments:12,h=t.steps!==void 0?t.steps:1,d=t.depth!==void 0?t.depth:1,u=t.bevelEnabled!==void 0?t.bevelEnabled:!0,f=t.bevelThickness!==void 0?t.bevelThickness:.2,p=t.bevelSize!==void 0?t.bevelSize:f-.1,x=t.bevelOffset!==void 0?t.bevelOffset:0,g=t.bevelSegments!==void 0?t.bevelSegments:3,m=t.extrudePath,y=t.UVGenerator!==void 0?t.UVGenerator:ib,S,v=!1,A,T,R,b;if(m){S=m.getSpacedPoints(h),v=!0,u=!1;let Q=m.isCatmullRomCurve3?m.closed:!1;A=m.computeFrenetFrames(h,Q),T=new _,R=new _,b=new _}u||(g=0,f=0,p=0,x=0);let w=a.extractPoints(c),P=w.shape,L=w.holes;if(!Ji.isClockWise(P)){P=P.reverse();for(let Q=0,se=L.length;Q<se;Q++){let oe=L[Q];Ji.isClockWise(oe)&&(L[Q]=oe.reverse())}}function D(Q){let oe=10000000000000001e-36,fe=Q[0];for(let xe=1;xe<=Q.length;xe++){let Ye=xe%Q.length,He=Q[Ye],Qe=He.x-fe.x,rt=He.y-fe.y,I=Qe*Qe+rt*rt,It=Math.max(Math.abs(He.x),Math.abs(He.y),Math.abs(fe.x),Math.abs(fe.y)),xt=oe*It*It;if(I<=xt){Q.splice(Ye,1),xe--;continue}fe=He}}D(P),L.forEach(D);let U=L.length,F=P;for(let Q=0;Q<U;Q++){let se=L[Q];P=P.concat(se)}function G(Q,se,oe){return se||et("ExtrudeGeometry: vec does not exist"),Q.clone().addScaledVector(se,oe)}let k=P.length;function ee(Q,se,oe){let fe,xe,Ye,He=Q.x-se.x,Qe=Q.y-se.y,rt=oe.x-Q.x,I=oe.y-Q.y,It=He*He+Qe*Qe,xt=He*I-Qe*rt;if(Math.abs(xt)>Number.EPSILON){let C=Math.sqrt(It),M=Math.sqrt(rt*rt+I*I),z=se.x-Qe/C,X=se.y+He/C,Z=oe.x-I/M,he=oe.y+rt/M,me=((Z-z)*I-(he-X)*rt)/(He*I-Qe*rt);fe=z+He*me-Q.x,xe=X+Qe*me-Q.y;let j=fe*fe+xe*xe;if(j<=2)return new Y(fe,xe);Ye=Math.sqrt(j/2)}else{let C=!1;He>Number.EPSILON?rt>Number.EPSILON&&(C=!0):He<-Number.EPSILON?rt<-Number.EPSILON&&(C=!0):Math.sign(Qe)===Math.sign(I)&&(C=!0),C?(fe=-Qe,xe=He,Ye=Math.sqrt(It)):(fe=He,xe=Qe,Ye=Math.sqrt(It/2))}return new Y(fe/Ye,xe/Ye)}let K=[];for(let Q=0,se=F.length,oe=se-1,fe=Q+1;Q<se;Q++,oe++,fe++)oe===se&&(oe=0),fe===se&&(fe=0),K[Q]=ee(F[Q],F[oe],F[fe]);let pe=[],ue,Te=K.concat();for(let Q=0,se=U;Q<se;Q++){let oe=L[Q];ue=[];for(let fe=0,xe=oe.length,Ye=xe-1,He=fe+1;fe<xe;fe++,Ye++,He++)Ye===xe&&(Ye=0),He===xe&&(He=0),ue[fe]=ee(oe[fe],oe[Ye],oe[He]);pe.push(ue),Te=Te.concat(ue)}let ht;if(g===0)ht=Ji.triangulateShape(F,L);else{let Q=[],se=[];for(let oe=0;oe<g;oe++){let fe=oe/g,xe=f*Math.cos(fe*Math.PI/2),Ye=p*Math.sin(fe*Math.PI/2)+x;for(let He=0,Qe=F.length;He<Qe;He++){let rt=G(F[He],K[He],Ye);Be(rt.x,rt.y,-xe),fe===0&&Q.push(rt)}for(let He=0,Qe=U;He<Qe;He++){let rt=L[He];ue=pe[He];let I=[];for(let It=0,xt=rt.length;It<xt;It++){let C=G(rt[It],ue[It],Ye);Be(C.x,C.y,-xe),fe===0&&I.push(C)}fe===0&&se.push(I)}}ht=Ji.triangulateShape(Q,se)}let Ft=ht.length,Ze=p+x;for(let Q=0;Q<k;Q++){let se=u?G(P[Q],Te[Q],Ze):P[Q];v?(R.copy(A.normals[0]).multiplyScalar(se.x),T.copy(A.binormals[0]).multiplyScalar(se.y),b.copy(S[0]).add(R).add(T),Be(b.x,b.y,b.z)):Be(se.x,se.y,0)}for(let Q=1;Q<=h;Q++)for(let se=0;se<k;se++){let oe=u?G(P[se],Te[se],Ze):P[se];v?(R.copy(A.normals[Q]).multiplyScalar(oe.x),T.copy(A.binormals[Q]).multiplyScalar(oe.y),b.copy(S[Q]).add(R).add(T),Be(b.x,b.y,b.z)):Be(oe.x,oe.y,d/h*Q)}for(let Q=g-1;Q>=0;Q--){let se=Q/g,oe=f*Math.cos(se*Math.PI/2),fe=p*Math.sin(se*Math.PI/2)+x;for(let xe=0,Ye=F.length;xe<Ye;xe++){let He=G(F[xe],K[xe],fe);Be(He.x,He.y,d+oe)}for(let xe=0,Ye=L.length;xe<Ye;xe++){let He=L[xe];ue=pe[xe];for(let Qe=0,rt=He.length;Qe<rt;Qe++){let I=G(He[Qe],ue[Qe],fe);v?Be(I.x,I.y+S[h-1].y,S[h-1].x+oe):Be(I.x,I.y,d+oe)}}}J(),$();function J(){let Q=r.length/3;if(u){let se=0,oe=k*se;for(let fe=0;fe<Ft;fe++){let xe=ht[fe];je(xe[2]+oe,xe[1]+oe,xe[0]+oe)}se=h+g*2,oe=k*se;for(let fe=0;fe<Ft;fe++){let xe=ht[fe];je(xe[0]+oe,xe[1]+oe,xe[2]+oe)}}else{for(let se=0;se<Ft;se++){let oe=ht[se];je(oe[2],oe[1],oe[0])}for(let se=0;se<Ft;se++){let oe=ht[se];je(oe[0]+k*h,oe[1]+k*h,oe[2]+k*h)}}n.addGroup(Q,r.length/3-Q,0)}function $(){let Q=r.length/3,se=0;ie(F,se),se+=F.length;for(let oe=0,fe=L.length;oe<fe;oe++){let xe=L[oe];ie(xe,se),se+=xe.length}n.addGroup(Q,r.length/3-Q,1)}function ie(Q,se){let oe=Q.length;for(;--oe>=0;){let fe=oe,xe=oe-1;xe<0&&(xe=Q.length-1);for(let Ye=0,He=h+g*2;Ye<He;Ye++){let Qe=k*Ye,rt=k*(Ye+1),I=se+fe+Qe,It=se+xe+Qe,xt=se+xe+rt,C=se+fe+rt;Oe(I,It,xt,C)}}}function Be(Q,se,oe){l.push(Q),l.push(se),l.push(oe)}function je(Q,se,oe){St(Q),St(se),St(oe);let fe=r.length/3,xe=y.generateTopUV(n,r,fe-3,fe-2,fe-1);Re(xe[0]),Re(xe[1]),Re(xe[2])}function Oe(Q,se,oe,fe){St(Q),St(se),St(fe),St(se),St(oe),St(fe);let xe=r.length/3,Ye=y.generateSideWallUV(n,r,xe-6,xe-3,xe-2,xe-1);Re(Ye[0]),Re(Ye[1]),Re(Ye[3]),Re(Ye[1]),Re(Ye[2]),Re(Ye[3])}function St(Q){r.push(l[Q*3+0]),r.push(l[Q*3+1]),r.push(l[Q*3+2])}function Re(Q){s.push(Q.x),s.push(Q.y)}}}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}toJSON(){let e=super.toJSON(),t=this.parameters.shapes,n=this.parameters.options;return rb(t,n,e)}static fromJSON(e,t){let n=[];for(let s=0,o=e.shapes.length;s<o;s++){let a=t[e.shapes[s]];n.push(a)}let r=e.options.extrudePath;return r!==void 0&&(e.options.extrudePath=new uc[r.type]().fromJSON(r)),new i(n,e.options)}},ib={generateTopUV:function(i,e,t,n,r){let s=e[t*3],o=e[t*3+1],a=e[n*3],l=e[n*3+1],c=e[r*3],h=e[r*3+1];return[new Y(s,o),new Y(a,l),new Y(c,h)]},generateSideWallUV:function(i,e,t,n,r,s){let o=e[t*3],a=e[t*3+1],l=e[t*3+2],c=e[n*3],h=e[n*3+1],d=e[n*3+2],u=e[r*3],f=e[r*3+1],p=e[r*3+2],x=e[s*3],g=e[s*3+1],m=e[s*3+2];return Math.abs(a-h)<Math.abs(o-c)?[new Y(o,1-l),new Y(c,1-d),new Y(u,1-p),new Y(x,1-m)]:[new Y(a,1-l),new Y(h,1-d),new Y(f,1-p),new Y(g,1-m)]}};function rb(i,e,t){if(t.shapes=[],Array.isArray(i))for(let n=0,r=i.length;n<r;n++){let s=i[n];t.shapes.push(s.uuid)}else t.shapes.push(i.uuid);return t.options=Object.assign({},e),e.extrudePath!==void 0&&(t.options.extrudePath=e.extrudePath.toJSON()),t}var Fe=class i extends Dt{constructor(e=1,t=1,n=1,r=1){super(),this.type="PlaneGeometry",this.parameters={width:e,height:t,widthSegments:n,heightSegments:r};let s=e/2,o=t/2,a=Math.floor(n),l=Math.floor(r),c=a+1,h=l+1,d=e/a,u=t/l,f=[],p=[],x=[],g=[];for(let m=0;m<h;m++){let y=m*u-o;for(let S=0;S<c;S++){let v=S*d-s;p.push(v,-y,0),x.push(0,0,1),g.push(S/a),g.push(1-m/l)}}for(let m=0;m<l;m++)for(let y=0;y<a;y++){let S=y+c*m,v=y+c*(m+1),A=y+1+c*(m+1),T=y+1+c*m;f.push(S,v,T),f.push(v,A,T)}this.setIndex(f),this.setAttribute("position",new tt(p,3)),this.setAttribute("normal",new tt(x,3)),this.setAttribute("uv",new tt(g,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new i(e.width,e.height,e.widthSegments,e.heightSegments)}};var gs=class i extends Dt{constructor(e=new mi([new Y(0,.5),new Y(-.5,-.5),new Y(.5,-.5)]),t=12){super(),this.type="ShapeGeometry",this.parameters={shapes:e,curveSegments:t};let n=[],r=[],s=[],o=[],a=0,l=0;if(Array.isArray(e)===!1)c(e);else for(let h=0;h<e.length;h++)c(e[h]),this.addGroup(a,l,h),a+=l,l=0;this.setIndex(n),this.setAttribute("position",new tt(r,3)),this.setAttribute("normal",new tt(s,3)),this.setAttribute("uv",new tt(o,2));function c(h){let d=r.length/3,u=h.extractPoints(t),f=u.shape,p=u.holes;Ji.isClockWise(f)===!1&&(f=f.reverse());for(let g=0,m=p.length;g<m;g++){let y=p[g];Ji.isClockWise(y)===!0&&(p[g]=y.reverse())}let x=Ji.triangulateShape(f,p);for(let g=0,m=p.length;g<m;g++){let y=p[g];f=f.concat(y)}for(let g=0,m=f.length;g<m;g++){let y=f[g];r.push(y.x,y.y,0),s.push(0,0,1),o.push(y.x,y.y)}for(let g=0,m=x.length;g<m;g++){let y=x[g],S=y[0]+d,v=y[1]+d,A=y[2]+d;n.push(S,v,A),l+=3}}}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}toJSON(){let e=super.toJSON(),t=this.parameters.shapes;return sb(t,e)}static fromJSON(e,t){let n=[];for(let r=0,s=e.shapes.length;r<s;r++){let o=t[e.shapes[r]];n.push(o)}return new i(n,e.curveSegments)}};function sb(i,e){if(e.shapes=[],Array.isArray(i))for(let t=0,n=i.length;t<n;t++){let r=i[t];e.shapes.push(r.uuid)}else e.shapes.push(i.uuid);return e}var gi=class i extends Dt{constructor(e=1,t=32,n=16,r=0,s=Math.PI*2,o=0,a=Math.PI){super(),this.type="SphereGeometry",this.parameters={radius:e,widthSegments:t,heightSegments:n,phiStart:r,phiLength:s,thetaStart:o,thetaLength:a},t=Math.max(3,Math.floor(t)),n=Math.max(2,Math.floor(n));let l=Math.min(o+a,Math.PI),c=0,h=[],d=new _,u=new _,f=[],p=[],x=[],g=[];for(let m=0;m<=n;m++){let y=[],S=m/n,v=o+S*a,A=e*Math.cos(v),T=Math.sqrt(e*e-A*A),R=0;m===0&&o===0?R=.5/t:m===n&&l===Math.PI&&(R=-.5/t);for(let b=0;b<=t;b++){let w=b/t,P=r+w*s;d.x=-T*Math.cos(P),d.y=A,d.z=T*Math.sin(P),p.push(d.x,d.y,d.z),u.copy(d).normalize(),x.push(u.x,u.y,u.z),g.push(w+R,1-S),y.push(c++)}h.push(y)}for(let m=0;m<n;m++)for(let y=0;y<t;y++){let S=h[m][y+1],v=h[m][y],A=h[m+1][y],T=h[m+1][y+1];(m!==0||o>0)&&f.push(S,v,T),(m!==n-1||l<Math.PI)&&f.push(v,A,T)}this.setIndex(f),this.setAttribute("position",new tt(p,3)),this.setAttribute("normal",new tt(x,3)),this.setAttribute("uv",new tt(g,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new i(e.radius,e.widthSegments,e.heightSegments,e.phiStart,e.phiLength,e.thetaStart,e.thetaLength)}};var gr=class i extends Dt{constructor(e=1,t=.4,n=12,r=48,s=Math.PI*2,o=0,a=Math.PI*2){super(),this.type="TorusGeometry",this.parameters={radius:e,tube:t,radialSegments:n,tubularSegments:r,arc:s,thetaStart:o,thetaLength:a},n=Math.floor(n),r=Math.floor(r);let l=[],c=[],h=[],d=[],u=new _,f=new _,p=new _;for(let x=0;x<=n;x++){let g=o+x/n*a;for(let m=0;m<=r;m++){let y=m/r*s;f.x=(e+t*Math.cos(g))*Math.cos(y),f.y=(e+t*Math.cos(g))*Math.sin(y),f.z=t*Math.sin(g),c.push(f.x,f.y,f.z),u.x=e*Math.cos(y),u.y=e*Math.sin(y),p.subVectors(f,u).normalize(),h.push(p.x,p.y,p.z),d.push(m/r),d.push(x/n)}}for(let x=1;x<=n;x++)for(let g=1;g<=r;g++){let m=(r+1)*x+g-1,y=(r+1)*(x-1)+g-1,S=(r+1)*(x-1)+g,v=(r+1)*x+g;l.push(m,y,v),l.push(y,S,v)}this.setIndex(l),this.setAttribute("position",new tt(c,3)),this.setAttribute("normal",new tt(h,3)),this.setAttribute("uv",new tt(d,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new i(e.radius,e.tube,e.radialSegments,e.tubularSegments,e.arc)}};var xs=class i extends Dt{constructor(e=new fa(new _(-1,-1,0),new _(-1,1,0),new _(1,1,0)),t=64,n=1,r=8,s=!1){super(),this.type="TubeGeometry",this.parameters={path:e,tubularSegments:t,radius:n,radialSegments:r,closed:s};let o=e.computeFrenetFrames(t,s);this.tangents=o.tangents,this.normals=o.normals,this.binormals=o.binormals;let a=new _,l=new _,c=new Y,h=new _,d=[],u=[],f=[],p=[];x(),this.setIndex(p),this.setAttribute("position",new tt(d,3)),this.setAttribute("normal",new tt(u,3)),this.setAttribute("uv",new tt(f,2));function x(){for(let S=0;S<t;S++)g(S);g(s===!1?t:0),y(),m()}function g(S){h=e.getPointAt(S/t,h);let v=o.normals[S],A=o.binormals[S];for(let T=0;T<=r;T++){let R=T/r*Math.PI*2,b=Math.sin(R),w=-Math.cos(R);l.x=w*v.x+b*A.x,l.y=w*v.y+b*A.y,l.z=w*v.z+b*A.z,l.normalize(),u.push(l.x,l.y,l.z),a.x=h.x+n*l.x,a.y=h.y+n*l.y,a.z=h.z+n*l.z,d.push(a.x,a.y,a.z)}}function m(){for(let S=1;S<=t;S++)for(let v=1;v<=r;v++){let A=(r+1)*(S-1)+(v-1),T=(r+1)*S+(v-1),R=(r+1)*S+v,b=(r+1)*(S-1)+v;p.push(A,T,b),p.push(T,R,b)}}function y(){for(let S=0;S<=t;S++)for(let v=0;v<=r;v++)c.x=S/t,c.y=v/r,f.push(c.x,c.y)}}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}toJSON(){let e=super.toJSON();return e.path=this.parameters.path.toJSON(),e}static fromJSON(e){return new i(new uc[e.path.type]().fromJSON(e.path),e.tubularSegments,e.radius,e.radialSegments,e.closed)}};function Ss(i){let e={};for(let t in i){e[t]={};for(let n in i[t]){let r=i[t][n];if(Vp(r))r.isRenderTargetTexture?(Xe("UniformsUtils: Textures of render targets cannot be cloned via cloneUniforms() or mergeUniforms()."),e[t][n]=null):e[t][n]=r.clone();else if(Array.isArray(r))if(Vp(r[0])){let s=[];for(let o=0,a=r.length;o<a;o++)s[o]=r[o].clone();e[t][n]=s}else e[t][n]=r.slice();else e[t][n]=r}}return e}function zn(i){let e={};for(let t=0;t<i.length;t++){let n=Ss(i[t]);for(let r in n)e[r]=n[r]}return e}function Vp(i){return i&&(i.isColor||i.isMatrix3||i.isMatrix4||i.isVector2||i.isVector3||i.isVector4||i.isTexture||i.isQuaternion)}function ob(i){let e=[];for(let t=0;t<i.length;t++)e.push(i[t].clone());return e}function Ud(i){let e=i.getRenderTarget();return e===null?i.outputColorSpace:e.isXRRenderTarget===!0?e.texture.colorSpace:Mt.workingColorSpace}var Vi={clone:Ss,merge:zn},ab=`void main() {
	gl_Position = projectionMatrix * modelViewMatrix * vec4( position, 1.0 );
}`,lb=`void main() {
	gl_FragColor = vec4( 1.0, 0.0, 0.0, 1.0 );
}`,at=class extends fi{constructor(e){super(),this.isShaderMaterial=!0,this.type="ShaderMaterial",this.defines={},this.uniforms={},this.uniformsGroups=[],this.vertexShader=ab,this.fragmentShader=lb,this.linewidth=1,this.wireframe=!1,this.wireframeLinewidth=1,this.fog=!1,this.lights=!1,this.clipping=!1,this.forceSinglePass=!0,this.extensions={clipCullDistance:!1,multiDraw:!1},this.defaultAttributeValues={color:[1,1,1],uv:[0,0],uv1:[0,0]},this.index0AttributeName=void 0,this.uniformsNeedUpdate=!1,this.glslVersion=null,e!==void 0&&this.setValues(e)}copy(e){return super.copy(e),this.fragmentShader=e.fragmentShader,this.vertexShader=e.vertexShader,this.uniforms=Ss(e.uniforms),this.uniformsGroups=ob(e.uniformsGroups),this.defines=Object.assign({},e.defines),this.wireframe=e.wireframe,this.wireframeLinewidth=e.wireframeLinewidth,this.fog=e.fog,this.lights=e.lights,this.clipping=e.clipping,this.extensions=Object.assign({},e.extensions),this.glslVersion=e.glslVersion,this.defaultAttributeValues=Object.assign({},e.defaultAttributeValues),this.index0AttributeName=e.index0AttributeName,this.uniformsNeedUpdate=e.uniformsNeedUpdate,this}toJSON(e){let t=super.toJSON(e);t.glslVersion=this.glslVersion,t.uniforms={};for(let r in this.uniforms){let o=this.uniforms[r].value;o&&o.isTexture?t.uniforms[r]={type:"t",value:o.toJSON(e).uuid}:o&&o.isColor?t.uniforms[r]={type:"c",value:o.getHex()}:o&&o.isVector2?t.uniforms[r]={type:"v2",value:o.toArray()}:o&&o.isVector3?t.uniforms[r]={type:"v3",value:o.toArray()}:o&&o.isVector4?t.uniforms[r]={type:"v4",value:o.toArray()}:o&&o.isMatrix3?t.uniforms[r]={type:"m3",value:o.toArray()}:o&&o.isMatrix4?t.uniforms[r]={type:"m4",value:o.toArray()}:t.uniforms[r]={value:o}}Object.keys(this.defines).length>0&&(t.defines=this.defines),t.vertexShader=this.vertexShader,t.fragmentShader=this.fragmentShader,t.lights=this.lights,t.clipping=this.clipping;let n={};for(let r in this.extensions)this.extensions[r]===!0&&(n[r]=!0);return Object.keys(n).length>0&&(t.extensions=n),t}fromJSON(e,t){if(super.fromJSON(e,t),e.uniforms!==void 0)for(let n in e.uniforms){let r=e.uniforms[n];switch(this.uniforms[n]={},r.type){case"t":this.uniforms[n].value=t[r.value]||null;break;case"c":this.uniforms[n].value=new re().setHex(r.value);break;case"v2":this.uniforms[n].value=new Y().fromArray(r.value);break;case"v3":this.uniforms[n].value=new _().fromArray(r.value);break;case"v4":this.uniforms[n].value=new qe().fromArray(r.value);break;case"m3":this.uniforms[n].value=new ot().fromArray(r.value);break;case"m4":this.uniforms[n].value=new Ve().fromArray(r.value);break;default:this.uniforms[n].value=r.value}}if(e.defines!==void 0&&(this.defines=e.defines),e.vertexShader!==void 0&&(this.vertexShader=e.vertexShader),e.fragmentShader!==void 0&&(this.fragmentShader=e.fragmentShader),e.glslVersion!==void 0&&(this.glslVersion=e.glslVersion),e.extensions!==void 0)for(let n in e.extensions)this.extensions[n]=e.extensions[n];return e.lights!==void 0&&(this.lights=e.lights),e.clipping!==void 0&&(this.clipping=e.clipping),this}},fc=class extends at{constructor(e){super(e),this.isRawShaderMaterial=!0,this.type="RawShaderMaterial"}};var Pn=class extends fi{constructor(e){super(),this.isMeshToonMaterial=!0,this.defines={TOON:""},this.type="MeshToonMaterial",this.color=new re(16777215),this.map=null,this.gradientMap=null,this.lightMap=null,this.lightMapIntensity=1,this.aoMap=null,this.aoMapIntensity=1,this.emissive=new re(0),this.emissiveIntensity=1,this.emissiveMap=null,this.bumpMap=null,this.bumpScale=1,this.normalMap=null,this.normalMapType=fh,this.normalScale=new Y(1,1),this.displacementMap=null,this.displacementScale=1,this.displacementBias=0,this.alphaMap=null,this.wireframe=!1,this.wireframeLinewidth=1,this.wireframeLinecap="round",this.wireframeLinejoin="round",this.fog=!0,this.setValues(e)}copy(e){return super.copy(e),this.color.copy(e.color),this.map=e.map,this.gradientMap=e.gradientMap,this.lightMap=e.lightMap,this.lightMapIntensity=e.lightMapIntensity,this.aoMap=e.aoMap,this.aoMapIntensity=e.aoMapIntensity,this.emissive.copy(e.emissive),this.emissiveMap=e.emissiveMap,this.emissiveIntensity=e.emissiveIntensity,this.bumpMap=e.bumpMap,this.bumpScale=e.bumpScale,this.normalMap=e.normalMap,this.normalMapType=e.normalMapType,this.normalScale.copy(e.normalScale),this.displacementMap=e.displacementMap,this.displacementScale=e.displacementScale,this.displacementBias=e.displacementBias,this.alphaMap=e.alphaMap,this.wireframe=e.wireframe,this.wireframeLinewidth=e.wireframeLinewidth,this.wireframeLinecap=e.wireframeLinecap,this.wireframeLinejoin=e.wireframeLinejoin,this.fog=e.fog,this}};var pc=class extends fi{constructor(e){super(),this.isMeshDepthMaterial=!0,this.type="MeshDepthMaterial",this.depthPacking=vm,this.map=null,this.alphaMap=null,this.displacementMap=null,this.displacementScale=1,this.displacementBias=0,this.wireframe=!1,this.wireframeLinewidth=1,this.setValues(e)}copy(e){return super.copy(e),this.depthPacking=e.depthPacking,this.map=e.map,this.alphaMap=e.alphaMap,this.displacementMap=e.displacementMap,this.displacementScale=e.displacementScale,this.displacementBias=e.displacementBias,this.wireframe=e.wireframe,this.wireframeLinewidth=e.wireframeLinewidth,this}},mc=class extends fi{constructor(e){super(),this.isMeshDistanceMaterial=!0,this.type="MeshDistanceMaterial",this.map=null,this.alphaMap=null,this.displacementMap=null,this.displacementScale=1,this.displacementBias=0,this.setValues(e)}copy(e){return super.copy(e),this.map=e.map,this.alphaMap=e.alphaMap,this.displacementMap=e.displacementMap,this.displacementScale=e.displacementScale,this.displacementBias=e.displacementBias,this}};function Ol(i,e){return!i||i.constructor===e?i:typeof e.BYTES_PER_ELEMENT=="number"?new e(i):Array.prototype.slice.call(i)}var Or=class{constructor(e,t,n,r){this.parameterPositions=e,this._cachedIndex=0,this.resultBuffer=r!==void 0?r:new t.constructor(n),this.sampleValues=t,this.valueSize=n,this.settings=null,this.DefaultSettings_={}}evaluate(e){let t=this.parameterPositions,n=this._cachedIndex,r=t[n],s=t[n-1];n:{e:{let o;t:{i:if(!(e<r)){for(let a=n+2;;){if(r===void 0){if(e<s)break i;return n=t.length,this._cachedIndex=n,this.copySampleValue_(n-1)}if(n===a)break;if(s=r,r=t[++n],e<r)break e}o=t.length;break t}if(!(e>=s)){let a=t[1];e<a&&(n=2,s=a);for(let l=n-2;;){if(s===void 0)return this._cachedIndex=0,this.copySampleValue_(0);if(n===l)break;if(r=s,s=t[--n-1],e>=s)break e}o=n,n=0;break t}break n}for(;n<o;){let a=n+o>>>1;e<t[a]?o=a:n=a+1}if(r=t[n],s=t[n-1],s===void 0)return this._cachedIndex=0,this.copySampleValue_(0);if(r===void 0)return n=t.length,this._cachedIndex=n,this.copySampleValue_(n-1)}this._cachedIndex=n,this.intervalChanged_(n,s,r)}return this.interpolate_(n,s,e,r)}getSettings_(){return this.settings||this.DefaultSettings_}copySampleValue_(e){let t=this.resultBuffer,n=this.sampleValues,r=this.valueSize,s=e*r;for(let o=0;o!==r;++o)t[o]=n[s+o];return t}interpolate_(){throw new Error("THREE.Interpolant: Call to abstract method.")}intervalChanged_(){}},gc=class extends Or{constructor(e,t,n,r){super(e,t,n,r),this._weightPrev=-0,this._offsetPrev=-0,this._weightNext=-0,this._offsetNext=-0,this.DefaultSettings_={endingStart:nd,endingEnd:nd}}intervalChanged_(e,t,n){let r=this.parameterPositions,s=e-2,o=e+1,a=r[s],l=r[o];if(a===void 0)switch(this.getSettings_().endingStart){case id:s=e,a=2*t-n;break;case rd:s=r.length-2,a=t+r[s]-r[s+1];break;default:s=e,a=n}if(l===void 0)switch(this.getSettings_().endingEnd){case id:o=e,l=2*n-t;break;case rd:o=1,l=n+r[1]-r[0];break;default:o=e-1,l=t}let c=(n-t)*.5,h=this.valueSize;this._weightPrev=c/(t-a),this._weightNext=c/(l-n),this._offsetPrev=s*h,this._offsetNext=o*h}interpolate_(e,t,n,r){let s=this.resultBuffer,o=this.sampleValues,a=this.valueSize,l=e*a,c=l-a,h=this._offsetPrev,d=this._offsetNext,u=this._weightPrev,f=this._weightNext,p=(n-t)/(r-t),x=p*p,g=x*p,m=-u*g+2*u*x-u*p,y=(1+u)*g+(-1.5-2*u)*x+(-.5+u)*p+1,S=(-1-f)*g+(1.5+f)*x+.5*p,v=f*g-f*x;for(let A=0;A!==a;++A)s[A]=m*o[h+A]+y*o[c+A]+S*o[l+A]+v*o[d+A];return s}},xc=class extends Or{constructor(e,t,n,r){super(e,t,n,r)}interpolate_(e,t,n,r){let s=this.resultBuffer,o=this.sampleValues,a=this.valueSize,l=e*a,c=l-a,h=(n-t)/(r-t),d=1-h;for(let u=0;u!==a;++u)s[u]=o[c+u]*d+o[l+u]*h;return s}},vc=class extends Or{constructor(e,t,n,r){super(e,t,n,r)}interpolate_(e){return this.copySampleValue_(e-1)}},yc=class extends Or{interpolate_(e,t,n,r){let s=this.resultBuffer,o=this.sampleValues,a=this.valueSize,l=e*a,c=l-a,h=this.inTangents,d=this.outTangents;if(!h||!d){let p=(n-t)/(r-t),x=1-p;for(let g=0;g!==a;++g)s[g]=o[c+g]*x+o[l+g]*p;return s}let u=a*2,f=e-1;for(let p=0;p!==a;++p){let x=o[c+p],g=o[l+p],m=f*u+p*2,y=d[m],S=d[m+1],v=e*u+p*2,A=h[v],T=h[v+1],R=(n-t)/(r-t),b,w,P,L,O;for(let D=0;D<8;D++){b=R*R,w=b*R,P=1-R,L=P*P,O=L*P;let F=O*t+3*L*R*y+3*P*b*A+w*r-n;if(Math.abs(F)<1e-10)break;let G=3*L*(y-t)+6*P*R*(A-y)+3*b*(r-A);if(Math.abs(G)<1e-10)break;R=R-F/G,R=Math.max(0,Math.min(1,R))}s[p]=O*x+3*L*R*S+3*P*b*T+w*g}return s}},xi=class{constructor(e,t,n,r){if(e===void 0)throw new Error("THREE.KeyframeTrack: track name is undefined");if(t===void 0||t.length===0)throw new Error("THREE.KeyframeTrack: no keyframes in track named "+e);this.name=e,this.times=Ol(t,this.TimeBufferType),this.values=Ol(n,this.ValueBufferType),this.setInterpolation(r||this.DefaultInterpolation)}static toJSON(e){let t=e.constructor,n;if(t.toJSON!==this.toJSON)n=t.toJSON(e);else{n={name:e.name,times:Ol(e.times,Array),values:Ol(e.values,Array)};let r=e.getInterpolation();r!==e.DefaultInterpolation&&(n.interpolation=r)}return n.type=e.ValueTypeName,n}InterpolantFactoryMethodDiscrete(e){return new vc(this.times,this.values,this.getValueSize(),e)}InterpolantFactoryMethodLinear(e){return new xc(this.times,this.values,this.getValueSize(),e)}InterpolantFactoryMethodSmooth(e){return new gc(this.times,this.values,this.getValueSize(),e)}InterpolantFactoryMethodBezier(e){let t=new yc(this.times,this.values,this.getValueSize(),e);return this.settings&&(t.inTangents=this.settings.inTangents,t.outTangents=this.settings.outTangents),t}setInterpolation(e){let t;switch(e){case $o:t=this.InterpolantFactoryMethodDiscrete;break;case Ql:t=this.InterpolantFactoryMethodLinear;break;case zl:t=this.InterpolantFactoryMethodSmooth;break;case td:t=this.InterpolantFactoryMethodBezier;break}if(t===void 0){let n="unsupported interpolation for "+this.ValueTypeName+" keyframe track named "+this.name;if(this.createInterpolant===void 0)if(e!==this.DefaultInterpolation)this.setInterpolation(this.DefaultInterpolation);else throw new Error(n);return Xe("KeyframeTrack:",n),this}return this.createInterpolant=t,this}getInterpolation(){switch(this.createInterpolant){case this.InterpolantFactoryMethodDiscrete:return $o;case this.InterpolantFactoryMethodLinear:return Ql;case this.InterpolantFactoryMethodSmooth:return zl;case this.InterpolantFactoryMethodBezier:return td}}getValueSize(){return this.values.length/this.times.length}shift(e){if(e!==0){let t=this.times;for(let n=0,r=t.length;n!==r;++n)t[n]+=e}return this}scale(e){if(e!==1){let t=this.times;for(let n=0,r=t.length;n!==r;++n)t[n]*=e}return this}trim(e,t){let n=this.times,r=n.length,s=0,o=r-1;for(;s!==r&&n[s]<e;)++s;for(;o!==-1&&n[o]>t;)--o;if(++o,s!==0||o!==r){s>=o&&(o=Math.max(o,1),s=o-1);let a=this.getValueSize();this.times=n.slice(s,o),this.values=this.values.slice(s*a,o*a)}return this}validate(){let e=!0,t=this.getValueSize();t-Math.floor(t)!==0&&(et("KeyframeTrack: Invalid value size in track.",this),e=!1);let n=this.times,r=this.values,s=n.length;s===0&&(et("KeyframeTrack: Track is empty.",this),e=!1);let o=null;for(let a=0;a!==s;a++){let l=n[a];if(typeof l=="number"&&isNaN(l)){et("KeyframeTrack: Time is not a valid number.",this,a,l),e=!1;break}if(o!==null&&o>l){et("KeyframeTrack: Out of order keys.",this,a,l,o),e=!1;break}o=l}if(r!==void 0&&Jv(r))for(let a=0,l=r.length;a!==l;++a){let c=r[a];if(isNaN(c)){et("KeyframeTrack: Value is not a valid number.",this,a,c),e=!1;break}}return e}optimize(){let e=this.times.slice(),t=this.values.slice(),n=this.getValueSize(),r=this.getInterpolation()===zl,s=e.length-1,o=1;for(let a=1;a<s;++a){let l=!1,c=e[a],h=e[a+1];if(c!==h&&(a!==1||c!==e[0]))if(r)l=!0;else{let d=a*n,u=d-n,f=d+n;for(let p=0;p!==n;++p){let x=t[d+p];if(x!==t[u+p]||x!==t[f+p]){l=!0;break}}}if(l){if(a!==o){e[o]=e[a];let d=a*n,u=o*n;for(let f=0;f!==n;++f)t[u+f]=t[d+f]}++o}}if(s>0){e[o]=e[s];for(let a=s*n,l=o*n,c=0;c!==n;++c)t[l+c]=t[a+c];++o}return o!==e.length?(this.times=e.slice(0,o),this.values=t.slice(0,o*n)):(this.times=e,this.values=t),this}clone(){let e=this.times.slice(),t=this.values.slice(),n=this.constructor,r=new n(this.name,e,t);return r.createInterpolant=this.createInterpolant,r}};xi.prototype.ValueTypeName="";xi.prototype.TimeBufferType=Float32Array;xi.prototype.ValueBufferType=Float32Array;xi.prototype.DefaultInterpolation=Ql;var Ur=class extends xi{constructor(e,t,n){super(e,t,n)}};Ur.prototype.ValueTypeName="bool";Ur.prototype.ValueBufferType=Array;Ur.prototype.DefaultInterpolation=$o;Ur.prototype.InterpolantFactoryMethodLinear=void 0;Ur.prototype.InterpolantFactoryMethodSmooth=void 0;var bc=class extends xi{constructor(e,t,n,r){super(e,t,n,r)}};bc.prototype.ValueTypeName="color";var Mc=class extends xi{constructor(e,t,n,r){super(e,t,n,r)}};Mc.prototype.ValueTypeName="number";var Sc=class extends Or{constructor(e,t,n,r){super(e,t,n,r)}interpolate_(e,t,n,r){let s=this.resultBuffer,o=this.sampleValues,a=this.valueSize,l=(n-t)/(r-t),c=e*a;for(let h=c+a;c!==h;c+=4)Cn.slerpFlat(s,0,o,c-a,o,c,l);return s}},ya=class extends xi{constructor(e,t,n,r){super(e,t,n,r)}InterpolantFactoryMethodLinear(e){return new Sc(this.times,this.values,this.getValueSize(),e)}};ya.prototype.ValueTypeName="quaternion";ya.prototype.InterpolantFactoryMethodSmooth=void 0;var Hr=class extends xi{constructor(e,t,n){super(e,t,n)}};Hr.prototype.ValueTypeName="string";Hr.prototype.ValueBufferType=Array;Hr.prototype.DefaultInterpolation=$o;Hr.prototype.InterpolantFactoryMethodLinear=void 0;Hr.prototype.InterpolantFactoryMethodSmooth=void 0;var Ec=class extends xi{constructor(e,t,n,r){super(e,t,n,r)}};Ec.prototype.ValueTypeName="vector";var _c=class{constructor(e,t,n){let r=this,s=!1,o=0,a=0,l,c=[];this.onStart=void 0,this.onLoad=e,this.onProgress=t,this.onError=n,this._abortController=null,this.itemStart=function(h){a++,s===!1&&r.onStart!==void 0&&r.onStart(h,o,a),s=!0},this.itemEnd=function(h){o++,r.onProgress!==void 0&&r.onProgress(h,o,a),o===a&&(s=!1,r.onLoad!==void 0&&r.onLoad())},this.itemError=function(h){r.onError!==void 0&&r.onError(h)},this.resolveURL=function(h){return h=h.normalize("NFC"),l?l(h):h},this.setURLModifier=function(h){return l=h,this},this.addHandler=function(h,d){return c.push(h,d),this},this.removeHandler=function(h){let d=c.indexOf(h);return d!==-1&&c.splice(d,2),this},this.getHandler=function(h){for(let d=0,u=c.length;d<u;d+=2){let f=c[d],p=c[d+1];if(f.global&&(f.lastIndex=0),f.test(h))return p}return null},this.abort=function(){return this.abortController.abort(),this._abortController=null,this}}get abortController(){return this._abortController||(this._abortController=new AbortController),this._abortController}},Fm=new _c,Tc=class{constructor(e){this.manager=e!==void 0?e:Fm,this.crossOrigin="anonymous",this.withCredentials=!1,this.path="",this.resourcePath="",this.requestHeader={},typeof __THREE_DEVTOOLS__<"u"&&__THREE_DEVTOOLS__.dispatchEvent(new CustomEvent("observe",{detail:this}))}load(){}loadAsync(e,t){let n=this;return new Promise(function(r,s){n.load(e,r,t,s)})}parse(){}setCrossOrigin(e){return this.crossOrigin=e,this}setWithCredentials(e){return this.withCredentials=e,this}setPath(e){return this.path=e,this}setResourcePath(e){return this.resourcePath=e,this}setRequestHeader(e){return this.requestHeader=e,this}abort(){return this}};Tc.DEFAULT_MATERIAL_NAME="__DEFAULT";var zr=class extends fn{constructor(e,t=1){super(),this.isLight=!0,this.type="Light",this.color=new re(e),this.intensity=t}dispose(){this.dispatchEvent({type:"dispose"})}copy(e,t){return super.copy(e,t),this.color.copy(e.color),this.intensity=e.intensity,this}toJSON(e){let t=super.toJSON(e);return t.object.color=this.color.getHex(),t.object.intensity=this.intensity,t}},ba=class extends zr{constructor(e,t,n){super(e,n),this.isHemisphereLight=!0,this.type="HemisphereLight",this.position.copy(fn.DEFAULT_UP),this.updateMatrix(),this.groundColor=new re(t)}copy(e,t){return super.copy(e,t),this.groundColor.copy(e.groundColor),this}toJSON(e){let t=super.toJSON(e);return t.object.groundColor=this.groundColor.getHex(),t}},ed=new Ve,Wp=new _,Xp=new _,Ma=class{constructor(e){this.camera=e,this.intensity=1,this.bias=0,this.biasNode=null,this.normalBias=0,this.radius=1,this.blurSamples=8,this.mapSize=new Y(512,512),this.mapType=Ln,this.map=null,this.mapPass=null,this.matrix=new Ve,this.autoUpdate=!0,this.needsUpdate=!1,this._frustum=new oo,this._frameExtents=new Y(1,1),this._viewportCount=1,this._viewports=[new qe(0,0,1,1)]}getViewportCount(){return this._viewportCount}getFrustum(){return this._frustum}updateMatrices(e){let t=this.camera,n=this.matrix;Wp.setFromMatrixPosition(e.matrixWorld),t.position.copy(Wp),Xp.setFromMatrixPosition(e.target.matrixWorld),t.lookAt(Xp),t.updateMatrixWorld(),ed.multiplyMatrices(t.projectionMatrix,t.matrixWorldInverse),this._frustum.setFromProjectionMatrix(ed,t.coordinateSystem,t.reversedDepth),t.coordinateSystem===no||t.reversedDepth?n.set(.5,0,0,.5,0,.5,0,.5,0,0,1,0,0,0,0,1):n.set(.5,0,0,.5,0,.5,0,.5,0,0,.5,.5,0,0,0,1),n.multiply(ed)}getViewport(e){return this._viewports[e]}getFrameExtents(){return this._frameExtents}dispose(){this.map&&this.map.dispose(),this.mapPass&&this.mapPass.dispose()}copy(e){return this.camera=e.camera.clone(),this.intensity=e.intensity,this.bias=e.bias,this.radius=e.radius,this.autoUpdate=e.autoUpdate,this.needsUpdate=e.needsUpdate,this.normalBias=e.normalBias,this.blurSamples=e.blurSamples,this.mapSize.copy(e.mapSize),this.biasNode=e.biasNode,this}clone(){return new this.constructor().copy(this)}toJSON(){let e={};return this.intensity!==1&&(e.intensity=this.intensity),this.bias!==0&&(e.bias=this.bias),this.normalBias!==0&&(e.normalBias=this.normalBias),this.radius!==1&&(e.radius=this.radius),(this.mapSize.x!==512||this.mapSize.y!==512)&&(e.mapSize=this.mapSize.toArray()),e.camera=this.camera.toJSON(!1).object,delete e.camera.matrix,e}},Ul=new _,Hl=new Cn,ji=new _,Sa=class extends fn{constructor(){super(),this.isCamera=!0,this.type="Camera",this.matrixWorldInverse=new Ve,this.projectionMatrix=new Ve,this.projectionMatrixInverse=new Ve,this.coordinateSystem=Oi,this._reversedDepth=!1}get reversedDepth(){return this._reversedDepth}copy(e,t){return super.copy(e,t),this.matrixWorldInverse.copy(e.matrixWorldInverse),this.projectionMatrix.copy(e.projectionMatrix),this.projectionMatrixInverse.copy(e.projectionMatrixInverse),this.coordinateSystem=e.coordinateSystem,this}getWorldDirection(e){return super.getWorldDirection(e).negate()}updateMatrixWorld(e){super.updateMatrixWorld(e),this.matrixWorld.decompose(Ul,Hl,ji),ji.x===1&&ji.y===1&&ji.z===1?this.matrixWorldInverse.copy(this.matrixWorld).invert():this.matrixWorldInverse.compose(Ul,Hl,ji.set(1,1,1)).invert()}updateWorldMatrix(e,t,n=!1){super.updateWorldMatrix(e,t,n),this.matrixWorld.decompose(Ul,Hl,ji),ji.x===1&&ji.y===1&&ji.z===1?this.matrixWorldInverse.copy(this.matrixWorld).invert():this.matrixWorldInverse.compose(Ul,Hl,ji.set(1,1,1)).invert()}clone(){return new this.constructor().copy(this)}},Lr=new _,Yp=new Y,Kp=new Y,Hn=class extends Sa{constructor(e=50,t=1,n=.1,r=2e3){super(),this.isPerspectiveCamera=!0,this.type="PerspectiveCamera",this.fov=e,this.zoom=1,this.near=n,this.far=r,this.focus=10,this.aspect=t,this.view=null,this.filmGauge=35,this.filmOffset=0,this.updateProjectionMatrix()}copy(e,t){return super.copy(e,t),this.fov=e.fov,this.zoom=e.zoom,this.near=e.near,this.far=e.far,this.focus=e.focus,this.aspect=e.aspect,this.view=e.view===null?null:Object.assign({},e.view),this.filmGauge=e.filmGauge,this.filmOffset=e.filmOffset,this}setFocalLength(e){let t=.5*this.getFilmHeight()/e;this.fov=fs*2*Math.atan(t),this.updateProjectionMatrix()}getFocalLength(){let e=Math.tan(Zo*.5*this.fov);return .5*this.getFilmHeight()/e}getEffectiveFOV(){return fs*2*Math.atan(Math.tan(Zo*.5*this.fov)/this.zoom)}getFilmWidth(){return this.filmGauge*Math.min(this.aspect,1)}getFilmHeight(){return this.filmGauge/Math.max(this.aspect,1)}getViewBounds(e,t,n){Lr.set(-1,-1,.5).applyMatrix4(this.projectionMatrixInverse),t.set(Lr.x,Lr.y).multiplyScalar(-e/Lr.z),Lr.set(1,1,.5).applyMatrix4(this.projectionMatrixInverse),n.set(Lr.x,Lr.y).multiplyScalar(-e/Lr.z)}getViewSize(e,t){return this.getViewBounds(e,Yp,Kp),t.subVectors(Kp,Yp)}setViewOffset(e,t,n,r,s,o){this.aspect=e/t,this.view===null&&(this.view={enabled:!0,fullWidth:1,fullHeight:1,offsetX:0,offsetY:0,width:1,height:1}),this.view.enabled=!0,this.view.fullWidth=e,this.view.fullHeight=t,this.view.offsetX=n,this.view.offsetY=r,this.view.width=s,this.view.height=o,this.updateProjectionMatrix()}clearViewOffset(){this.view!==null&&(this.view.enabled=!1),this.updateProjectionMatrix()}updateProjectionMatrix(){let e=this.near,t=e*Math.tan(Zo*.5*this.fov)/this.zoom,n=2*t,r=this.aspect*n,s=-.5*r,o=this.view;if(this.view!==null&&this.view.enabled){let l=o.fullWidth,c=o.fullHeight;s+=o.offsetX*r/l,t-=o.offsetY*n/c,r*=o.width/l,n*=o.height/c}let a=this.filmOffset;a!==0&&(s+=e*a/this.getFilmWidth()),this.projectionMatrix.makePerspective(s,s+r,t,t-n,e,this.far,this.coordinateSystem,this.reversedDepth),this.projectionMatrixInverse.copy(this.projectionMatrix).invert()}toJSON(e){let t=super.toJSON(e);return t.object.fov=this.fov,t.object.zoom=this.zoom,t.object.near=this.near,t.object.far=this.far,t.object.focus=this.focus,t.object.aspect=this.aspect,this.view!==null&&(t.object.view=Object.assign({},this.view)),t.object.filmGauge=this.filmGauge,t.object.filmOffset=this.filmOffset,t}},ud=class extends Ma{constructor(){super(new Hn(50,1,.5,500)),this.isSpotLightShadow=!0,this.focus=1,this.aspect=1}updateMatrices(e){let t=this.camera,n=fs*2*e.angle*this.focus,r=this.mapSize.width/this.mapSize.height*this.aspect,s=e.distance||t.far;(n!==t.fov||r!==t.aspect||s!==t.far)&&(t.fov=n,t.aspect=r,t.far=s,t.updateProjectionMatrix()),super.updateMatrices(e)}copy(e){return super.copy(e),this.focus=e.focus,this}},$i=class extends zr{constructor(e,t,n=0,r=Math.PI/3,s=0,o=2){super(e,t),this.isSpotLight=!0,this.type="SpotLight",this.position.copy(fn.DEFAULT_UP),this.updateMatrix(),this.target=new fn,this.distance=n,this.angle=r,this.penumbra=s,this.decay=o,this.map=null,this.shadow=new ud}get power(){return this.intensity*Math.PI}set power(e){this.intensity=e/Math.PI}dispose(){super.dispose(),this.shadow.dispose()}copy(e,t){return super.copy(e,t),this.distance=e.distance,this.angle=e.angle,this.penumbra=e.penumbra,this.decay=e.decay,this.target=e.target.clone(),this.map=e.map,this.shadow=e.shadow.clone(),this}toJSON(e){let t=super.toJSON(e);return t.object.distance=this.distance,t.object.angle=this.angle,t.object.decay=this.decay,t.object.penumbra=this.penumbra,t.object.target=this.target.uuid,this.map&&this.map.isTexture&&(t.object.map=this.map.toJSON(e).uuid),t.object.shadow=this.shadow.toJSON(),t}},dd=class extends Ma{constructor(){super(new Hn(90,1,.5,500)),this.isPointLightShadow=!0}},xr=class extends zr{constructor(e,t,n=0,r=2){super(e,t),this.isPointLight=!0,this.type="PointLight",this.distance=n,this.decay=r,this.shadow=new dd}get power(){return this.intensity*4*Math.PI}set power(e){this.intensity=e/(4*Math.PI)}dispose(){super.dispose(),this.shadow.dispose()}copy(e,t){return super.copy(e,t),this.distance=e.distance,this.decay=e.decay,this.shadow=e.shadow.clone(),this}toJSON(e){let t=super.toJSON(e);return t.object.distance=this.distance,t.object.decay=this.decay,t.object.shadow=this.shadow.toJSON(),t}},si=class extends Sa{constructor(e=-1,t=1,n=1,r=-1,s=.1,o=2e3){super(),this.isOrthographicCamera=!0,this.type="OrthographicCamera",this.zoom=1,this.view=null,this.left=e,this.right=t,this.top=n,this.bottom=r,this.near=s,this.far=o,this.updateProjectionMatrix()}copy(e,t){return super.copy(e,t),this.left=e.left,this.right=e.right,this.top=e.top,this.bottom=e.bottom,this.near=e.near,this.far=e.far,this.zoom=e.zoom,this.view=e.view===null?null:Object.assign({},e.view),this}setViewOffset(e,t,n,r,s,o){this.view===null&&(this.view={enabled:!0,fullWidth:1,fullHeight:1,offsetX:0,offsetY:0,width:1,height:1}),this.view.enabled=!0,this.view.fullWidth=e,this.view.fullHeight=t,this.view.offsetX=n,this.view.offsetY=r,this.view.width=s,this.view.height=o,this.updateProjectionMatrix()}clearViewOffset(){this.view!==null&&(this.view.enabled=!1),this.updateProjectionMatrix()}updateProjectionMatrix(){let e=(this.right-this.left)/(2*this.zoom),t=(this.top-this.bottom)/(2*this.zoom),n=(this.right+this.left)/2,r=(this.top+this.bottom)/2,s=n-e,o=n+e,a=r+t,l=r-t;if(this.view!==null&&this.view.enabled){let c=(this.right-this.left)/this.view.fullWidth/this.zoom,h=(this.top-this.bottom)/this.view.fullHeight/this.zoom;s+=c*this.view.offsetX,o=s+c*this.view.width,a-=h*this.view.offsetY,l=a-h*this.view.height}this.projectionMatrix.makeOrthographic(s,o,a,l,this.near,this.far,this.coordinateSystem,this.reversedDepth),this.projectionMatrixInverse.copy(this.projectionMatrix).invert()}toJSON(e){let t=super.toJSON(e);return t.object.zoom=this.zoom,t.object.left=this.left,t.object.right=this.right,t.object.top=this.top,t.object.bottom=this.bottom,t.object.near=this.near,t.object.far=this.far,this.view!==null&&(t.object.view=Object.assign({},this.view)),t}},fd=class extends Ma{constructor(){super(new si(-5,5,5,-5,.5,500)),this.isDirectionalLightShadow=!0}},Ea=class extends zr{constructor(e,t){super(e,t),this.isDirectionalLight=!0,this.type="DirectionalLight",this.position.copy(fn.DEFAULT_UP),this.updateMatrix(),this.target=new fn,this.shadow=new fd}dispose(){super.dispose(),this.shadow.dispose()}copy(e){return super.copy(e),this.target=e.target.clone(),this.shadow=e.shadow.clone(),this}toJSON(e){let t=super.toJSON(e);return t.object.shadow=this.shadow.toJSON(),t.object.target=this.target.uuid,t}},_a=class extends zr{constructor(e,t){super(e,t),this.isAmbientLight=!0,this.type="AmbientLight"}};var kr=class extends Dt{constructor(){super(),this.isInstancedBufferGeometry=!0,this.type="InstancedBufferGeometry",this.instanceCount=1/0}copy(e){return super.copy(e),this.instanceCount=e.instanceCount,this}toJSON(){let e=super.toJSON();return e.instanceCount=this.instanceCount,e.isInstancedBufferGeometry=!0,e}};var Qs=-90,$s=1,wc=class extends fn{constructor(e,t,n){super(),this.type="CubeCamera",this.renderTarget=n,this.coordinateSystem=null,this.activeMipmapLevel=0;let r=new Hn(Qs,$s,e,t);r.layers=this.layers,this.add(r);let s=new Hn(Qs,$s,e,t);s.layers=this.layers,this.add(s);let o=new Hn(Qs,$s,e,t);o.layers=this.layers,this.add(o);let a=new Hn(Qs,$s,e,t);a.layers=this.layers,this.add(a);let l=new Hn(Qs,$s,e,t);l.layers=this.layers,this.add(l);let c=new Hn(Qs,$s,e,t);c.layers=this.layers,this.add(c)}updateCoordinateSystem(){let e=this.coordinateSystem,t=this.children.concat(),[n,r,s,o,a,l]=t;for(let c of t)this.remove(c);if(e===Oi)n.up.set(0,1,0),n.lookAt(1,0,0),r.up.set(0,1,0),r.lookAt(-1,0,0),s.up.set(0,0,-1),s.lookAt(0,1,0),o.up.set(0,0,1),o.lookAt(0,-1,0),a.up.set(0,1,0),a.lookAt(0,0,1),l.up.set(0,1,0),l.lookAt(0,0,-1);else if(e===no)n.up.set(0,-1,0),n.lookAt(-1,0,0),r.up.set(0,-1,0),r.lookAt(1,0,0),s.up.set(0,0,1),s.lookAt(0,1,0),o.up.set(0,0,-1),o.lookAt(0,-1,0),a.up.set(0,-1,0),a.lookAt(0,0,1),l.up.set(0,-1,0),l.lookAt(0,0,-1);else throw new Error("THREE.CubeCamera.updateCoordinateSystem(): Invalid coordinate system: "+e);for(let c of t)this.add(c),c.updateMatrixWorld()}update(e,t){this.parent===null&&this.updateMatrixWorld();let{renderTarget:n,activeMipmapLevel:r}=this;this.coordinateSystem!==e.coordinateSystem&&(this.coordinateSystem=e.coordinateSystem,this.updateCoordinateSystem());let[s,o,a,l,c,h]=this.children,d=e.getRenderTarget(),u=e.getActiveCubeFace(),f=e.getActiveMipmapLevel(),p=e.xr.enabled;e.xr.enabled=!1;let x=n.texture.generateMipmaps;n.texture.generateMipmaps=!1;let g=!1;e.isWebGLRenderer===!0?g=e.state.buffers.depth.getReversed():g=e.reversedDepthBuffer,e.setRenderTarget(n,0,r),g&&e.autoClear===!1&&e.clearDepth(),e.render(t,s),e.setRenderTarget(n,1,r),g&&e.autoClear===!1&&e.clearDepth(),e.render(t,o),e.setRenderTarget(n,2,r),g&&e.autoClear===!1&&e.clearDepth(),e.render(t,a),e.setRenderTarget(n,3,r),g&&e.autoClear===!1&&e.clearDepth(),e.render(t,l),e.setRenderTarget(n,4,r),g&&e.autoClear===!1&&e.clearDepth(),e.render(t,c),n.texture.generateMipmaps=x,e.setRenderTarget(n,5,r),g&&e.autoClear===!1&&e.clearDepth(),e.render(t,h),e.setRenderTarget(d,u,f),e.xr.enabled=p,n.texture.needsPMREMUpdate=!0}},Ac=class extends Hn{constructor(e=[]){super(),this.isArrayCamera=!0,this.isMultiViewCamera=!1,this.cameras=e}},Ta=class{constructor(){this._previousTime=0,this._currentTime=0,this._startTime=performance.now(),this._delta=0,this._elapsed=0,this._timescale=1,this._document=null,this._pageVisibilityHandler=null}connect(e){this._document=e,e.hidden!==void 0&&(this._pageVisibilityHandler=cb.bind(this),e.addEventListener("visibilitychange",this._pageVisibilityHandler,!1))}disconnect(){this._pageVisibilityHandler!==null&&(this._document.removeEventListener("visibilitychange",this._pageVisibilityHandler),this._pageVisibilityHandler=null),this._document=null}getDelta(){return this._delta/1e3}getElapsed(){return this._elapsed/1e3}getTimescale(){return this._timescale}setTimescale(e){return this._timescale=e,this}reset(){return this._currentTime=performance.now()-this._startTime,this}dispose(){this.disconnect()}update(e){return this._pageVisibilityHandler!==null&&this._document.hidden===!0?this._delta=0:(this._previousTime=this._currentTime,this._currentTime=(e!==void 0?e:performance.now())-this._startTime,this._delta=(this._currentTime-this._previousTime)*this._timescale,this._elapsed+=this._delta),this}};function cb(){this._document.hidden===!1&&this.reset()}var Hd="\\[\\]\\.:\\/",hb=new RegExp("["+Hd+"]","g"),zd="[^"+Hd+"]",ub="[^"+Hd.replace("\\.","")+"]",db=/((?:WC+[\/:])*)/.source.replace("WC",zd),fb=/(WCOD+)?/.source.replace("WCOD",ub),pb=/(?:\.(WC+)(?:\[(.+)\])?)?/.source.replace("WC",zd),mb=/\.(WC+)(?:\[(.+)\])?/.source.replace("WC",zd),gb=new RegExp("^"+db+fb+pb+mb+"$"),xb=["material","materials","bones","map"],pd=class{constructor(e,t,n){let r=n||Yt.parseTrackName(t);this._targetGroup=e,this._bindings=e.subscribe_(t,r)}getValue(e,t){this.bind();let n=this._targetGroup.nCachedObjects_,r=this._bindings[n];r!==void 0&&r.getValue(e,t)}setValue(e,t){let n=this._bindings;for(let r=this._targetGroup.nCachedObjects_,s=n.length;r!==s;++r)n[r].setValue(e,t)}bind(){let e=this._bindings;for(let t=this._targetGroup.nCachedObjects_,n=e.length;t!==n;++t)e[t].bind()}unbind(){let e=this._bindings;for(let t=this._targetGroup.nCachedObjects_,n=e.length;t!==n;++t)e[t].unbind()}},Yt=class i{constructor(e,t,n){this.path=t,this.parsedPath=n||i.parseTrackName(t),this.node=i.findNode(e,this.parsedPath.nodeName),this.rootNode=e,this.getValue=this._getValue_unbound,this.setValue=this._setValue_unbound}static create(e,t,n){return e&&e.isAnimationObjectGroup?new i.Composite(e,t,n):new i(e,t,n)}static sanitizeNodeName(e){return e.replace(/\s/g,"_").replace(hb,"")}static parseTrackName(e){let t=gb.exec(e);if(t===null)throw new Error("THREE.PropertyBinding: Cannot parse trackName: "+e);let n={nodeName:t[2],objectName:t[3],objectIndex:t[4],propertyName:t[5],propertyIndex:t[6]},r=n.nodeName&&n.nodeName.lastIndexOf(".");if(r!==void 0&&r!==-1){let s=n.nodeName.substring(r+1);xb.indexOf(s)!==-1&&(n.nodeName=n.nodeName.substring(0,r),n.objectName=s)}if(n.propertyName===null||n.propertyName.length===0)throw new Error("THREE.PropertyBinding: can not parse propertyName from trackName: "+e);return n}static findNode(e,t){if(t===void 0||t===""||t==="."||t===-1||t===e.name||t===e.uuid)return e;if(e.skeleton){let n=e.skeleton.getBoneByName(t);if(n!==void 0)return n}if(e.children){let n=function(s){for(let o=0;o<s.length;o++){let a=s[o];if(a.name===t||a.uuid===t)return a;let l=n(a.children);if(l)return l}return null},r=n(e.children);if(r)return r}return null}_getValue_unavailable(){}_setValue_unavailable(){}_getValue_direct(e,t){e[t]=this.targetObject[this.propertyName]}_getValue_array(e,t){let n=this.resolvedProperty;for(let r=0,s=n.length;r!==s;++r)e[t++]=n[r]}_getValue_arrayElement(e,t){e[t]=this.resolvedProperty[this.propertyIndex]}_getValue_toArray(e,t){this.resolvedProperty.toArray(e,t)}_setValue_direct(e,t){this.targetObject[this.propertyName]=e[t]}_setValue_direct_setNeedsUpdate(e,t){this.targetObject[this.propertyName]=e[t],this.targetObject.needsUpdate=!0}_setValue_direct_setMatrixWorldNeedsUpdate(e,t){this.targetObject[this.propertyName]=e[t],this.targetObject.matrixWorldNeedsUpdate=!0}_setValue_array(e,t){let n=this.resolvedProperty;for(let r=0,s=n.length;r!==s;++r)n[r]=e[t++]}_setValue_array_setNeedsUpdate(e,t){let n=this.resolvedProperty;for(let r=0,s=n.length;r!==s;++r)n[r]=e[t++];this.targetObject.needsUpdate=!0}_setValue_array_setMatrixWorldNeedsUpdate(e,t){let n=this.resolvedProperty;for(let r=0,s=n.length;r!==s;++r)n[r]=e[t++];this.targetObject.matrixWorldNeedsUpdate=!0}_setValue_arrayElement(e,t){this.resolvedProperty[this.propertyIndex]=e[t]}_setValue_arrayElement_setNeedsUpdate(e,t){this.resolvedProperty[this.propertyIndex]=e[t],this.targetObject.needsUpdate=!0}_setValue_arrayElement_setMatrixWorldNeedsUpdate(e,t){this.resolvedProperty[this.propertyIndex]=e[t],this.targetObject.matrixWorldNeedsUpdate=!0}_setValue_fromArray(e,t){this.resolvedProperty.fromArray(e,t)}_setValue_fromArray_setNeedsUpdate(e,t){this.resolvedProperty.fromArray(e,t),this.targetObject.needsUpdate=!0}_setValue_fromArray_setMatrixWorldNeedsUpdate(e,t){this.resolvedProperty.fromArray(e,t),this.targetObject.matrixWorldNeedsUpdate=!0}_getValue_unbound(e,t){this.bind(),this.getValue(e,t)}_setValue_unbound(e,t){this.bind(),this.setValue(e,t)}bind(){let e=this.node,t=this.parsedPath,n=t.objectName,r=t.propertyName,s=t.propertyIndex;if(e||(e=i.findNode(this.rootNode,t.nodeName),this.node=e),this.getValue=this._getValue_unavailable,this.setValue=this._setValue_unavailable,!e){Xe("PropertyBinding: No target node found for track: "+this.path+".");return}if(n){let c=t.objectIndex;switch(n){case"materials":if(!e.material){et("PropertyBinding: Can not bind to material as node does not have a material.",this);return}if(!e.material.materials){et("PropertyBinding: Can not bind to material.materials as node.material does not have a materials array.",this);return}e=e.material.materials;break;case"bones":if(!e.skeleton){et("PropertyBinding: Can not bind to bones as node does not have a skeleton.",this);return}e=e.skeleton.bones;for(let h=0;h<e.length;h++)if(e[h].name===c){c=h;break}break;case"map":if("map"in e){e=e.map;break}if(!e.material){et("PropertyBinding: Can not bind to material as node does not have a material.",this);return}if(!e.material.map){et("PropertyBinding: Can not bind to material.map as node.material does not have a map.",this);return}e=e.material.map;break;default:if(e[n]===void 0){et("PropertyBinding: Can not bind to objectName of node undefined.",this);return}e=e[n]}if(c!==void 0){if(e[c]===void 0){et("PropertyBinding: Trying to bind to objectIndex of objectName, but is undefined.",this,e);return}e=e[c]}}let o=e[r];if(o===void 0){let c=t.nodeName;et("PropertyBinding: Trying to update property for track: "+c+"."+r+" but it wasn't found.",e);return}let a=this.Versioning.None;this.targetObject=e,e.isMaterial===!0?a=this.Versioning.NeedsUpdate:e.isObject3D===!0&&(a=this.Versioning.MatrixWorldNeedsUpdate);let l=this.BindingType.Direct;if(s!==void 0){if(r==="morphTargetInfluences"){if(!e.geometry){et("PropertyBinding: Can not bind to morphTargetInfluences because node does not have a geometry.",this);return}if(!e.geometry.morphAttributes){et("PropertyBinding: Can not bind to morphTargetInfluences because node does not have a geometry.morphAttributes.",this);return}e.morphTargetDictionary[s]!==void 0&&(s=e.morphTargetDictionary[s])}l=this.BindingType.ArrayElement,this.resolvedProperty=o,this.propertyIndex=s}else o.fromArray!==void 0&&o.toArray!==void 0?(l=this.BindingType.HasFromToArray,this.resolvedProperty=o):Array.isArray(o)?(l=this.BindingType.EntireArray,this.resolvedProperty=o):this.propertyName=r;this.getValue=this.GetterByBindingType[l],this.setValue=this.SetterByBindingTypeAndVersioning[l][a]}unbind(){this.node=null,this.getValue=this._getValue_unbound,this.setValue=this._setValue_unbound}};Yt.Composite=pd;Yt.prototype.BindingType={Direct:0,EntireArray:1,ArrayElement:2,HasFromToArray:3};Yt.prototype.Versioning={None:0,NeedsUpdate:1,MatrixWorldNeedsUpdate:2};Yt.prototype.GetterByBindingType=[Yt.prototype._getValue_direct,Yt.prototype._getValue_array,Yt.prototype._getValue_arrayElement,Yt.prototype._getValue_toArray];Yt.prototype.SetterByBindingTypeAndVersioning=[[Yt.prototype._setValue_direct,Yt.prototype._setValue_direct_setNeedsUpdate,Yt.prototype._setValue_direct_setMatrixWorldNeedsUpdate],[Yt.prototype._setValue_array,Yt.prototype._setValue_array_setNeedsUpdate,Yt.prototype._setValue_array_setMatrixWorldNeedsUpdate],[Yt.prototype._setValue_arrayElement,Yt.prototype._setValue_arrayElement_setNeedsUpdate,Yt.prototype._setValue_arrayElement_setMatrixWorldNeedsUpdate],[Yt.prototype._setValue_fromArray,Yt.prototype._setValue_fromArray_setNeedsUpdate,Yt.prototype._setValue_fromArray_setMatrixWorldNeedsUpdate]];var NA=new Float32Array(1);var Gr=class{constructor(e=1,t=0,n=0){this.radius=e,this.phi=t,this.theta=n}set(e,t,n){return this.radius=e,this.phi=t,this.theta=n,this}copy(e){return this.radius=e.radius,this.phi=e.phi,this.theta=e.theta,this}makeSafe(){return this.phi=vt(this.phi,1e-6,Math.PI-1e-6),this}setFromVector3(e){return this.setFromCartesianCoords(e.x,e.y,e.z)}setFromCartesianCoords(e,t,n){return this.radius=Math.sqrt(e*e+t*t+n*n),this.radius===0?(this.theta=0,this.phi=0):(this.theta=Math.atan2(e,n),this.phi=Math.acos(vt(t/this.radius,-1,1))),this}clone(){return new this.constructor().copy(this)}};var md=class i{static{i.prototype.isMatrix2=!0}constructor(e,t,n,r){this.elements=[1,0,0,1],e!==void 0&&this.set(e,t,n,r)}identity(){return this.set(1,0,0,1),this}fromArray(e,t=0){for(let n=0;n<4;n++)this.elements[n]=e[n+t];return this}set(e,t,n,r){let s=this.elements;return s[0]=e,s[2]=t,s[1]=n,s[3]=r,this}};var wa=class extends Ui{constructor(e,t=null){super(),this.object=e,this.domElement=t,this.enabled=!0,this.state=-1,this.keys={},this.mouseButtons={LEFT:null,MIDDLE:null,RIGHT:null},this.touches={ONE:null,TWO:null}}connect(e){if(e===void 0){Xe("Controls: connect() now requires an element.");return}this.domElement!==null&&this.disconnect(),this.domElement=e}disconnect(){}dispose(){}update(){}};function kd(i,e,t,n){let r=vb(n);switch(t){case Ld:return i*e;case po:return i*e/r.components*r.byteLength;case Bc:return i*e/r.components*r.byteLength;case Kr:return i*e*2/r.components*r.byteLength;case Fc:return i*e*2/r.components*r.byteLength;case Id:return i*e*3/r.components*r.byteLength;case Ci:return i*e*4/r.components*r.byteLength;case Nc:return i*e*4/r.components*r.byteLength;case Ca:case Pa:return Math.floor((i+3)/4)*Math.floor((e+3)/4)*8;case La:case Ia:return Math.floor((i+3)/4)*Math.floor((e+3)/4)*16;case Uc:case zc:return Math.max(i,16)*Math.max(e,8)/4;case Oc:case Hc:return Math.max(i,8)*Math.max(e,8)/2;case kc:case Gc:case Wc:case Xc:return Math.floor((i+3)/4)*Math.floor((e+3)/4)*8;case Vc:case Da:case Yc:return Math.floor((i+3)/4)*Math.floor((e+3)/4)*16;case Kc:return Math.floor((i+3)/4)*Math.floor((e+3)/4)*16;case qc:return Math.floor((i+4)/5)*Math.floor((e+3)/4)*16;case Zc:return Math.floor((i+4)/5)*Math.floor((e+4)/5)*16;case jc:return Math.floor((i+5)/6)*Math.floor((e+4)/5)*16;case Jc:return Math.floor((i+5)/6)*Math.floor((e+5)/6)*16;case Qc:return Math.floor((i+7)/8)*Math.floor((e+4)/5)*16;case $c:return Math.floor((i+7)/8)*Math.floor((e+5)/6)*16;case eh:return Math.floor((i+7)/8)*Math.floor((e+7)/8)*16;case th:return Math.floor((i+9)/10)*Math.floor((e+4)/5)*16;case nh:return Math.floor((i+9)/10)*Math.floor((e+5)/6)*16;case ih:return Math.floor((i+9)/10)*Math.floor((e+7)/8)*16;case rh:return Math.floor((i+9)/10)*Math.floor((e+9)/10)*16;case sh:return Math.floor((i+11)/12)*Math.floor((e+9)/10)*16;case oh:return Math.floor((i+11)/12)*Math.floor((e+11)/12)*16;case ah:case lh:case ch:return Math.ceil(i/4)*Math.ceil(e/4)*16;case hh:case uh:return Math.ceil(i/4)*Math.ceil(e/4)*8;case Ba:case dh:return Math.ceil(i/4)*Math.ceil(e/4)*16}throw new Error(`Unable to determine texture byte length for ${t} format.`)}function vb(i){switch(i){case Ln:case Ad:return{byteLength:1,components:1};case uo:case Rd:case Kt:return{byteLength:2,components:1};case Ic:case Dc:return{byteLength:2,components:4};case vi:case Lc:case Ri:return{byteLength:4,components:1};case Cd:case Pd:return{byteLength:4,components:3}}throw new Error(`THREE.TextureUtils: Unknown texture type ${i}.`)}typeof __THREE_DEVTOOLS__<"u"&&__THREE_DEVTOOLS__.dispatchEvent(new CustomEvent("register",{detail:{revision:"185"}}));typeof window<"u"&&(window.__THREE__?Xe("WARNING: Multiple instances of Three.js being imported."):window.__THREE__="185");function r0(){let i=null,e=!1,t=null,n=null;function r(s,o){t(s,o),n=i.requestAnimationFrame(r)}return{start:function(){e!==!0&&t!==null&&i!==null&&(n=i.requestAnimationFrame(r),e=!0)},stop:function(){i!==null&&i.cancelAnimationFrame(n),e=!1},setAnimationLoop:function(s){t=s},setContext:function(s){i=s}}}function Tb(i){let e=new WeakMap;function t(a,l){let c=a.array,h=a.usage,d=c.byteLength,u=i.createBuffer();i.bindBuffer(l,u),i.bufferData(l,c,h),a.onUploadCallback();let f;if(c instanceof Float32Array)f=i.FLOAT;else if(typeof Float16Array<"u"&&c instanceof Float16Array)f=i.HALF_FLOAT;else if(c instanceof Uint16Array)a.isFloat16BufferAttribute?f=i.HALF_FLOAT:f=i.UNSIGNED_SHORT;else if(c instanceof Int16Array)f=i.SHORT;else if(c instanceof Uint32Array)f=i.UNSIGNED_INT;else if(c instanceof Int32Array)f=i.INT;else if(c instanceof Int8Array)f=i.BYTE;else if(c instanceof Uint8Array)f=i.UNSIGNED_BYTE;else if(c instanceof Uint8ClampedArray)f=i.UNSIGNED_BYTE;else throw new Error("THREE.WebGLAttributes: Unsupported buffer data format: "+c);return{buffer:u,type:f,bytesPerElement:c.BYTES_PER_ELEMENT,version:a.version,size:d}}function n(a,l,c){let h=l.array,d=l.updateRanges;if(i.bindBuffer(c,a),d.length===0)i.bufferSubData(c,0,h);else{d.sort((f,p)=>f.start-p.start);let u=0;for(let f=1;f<d.length;f++){let p=d[u],x=d[f];x.start<=p.start+p.count+1?p.count=Math.max(p.count,x.start+x.count-p.start):(++u,d[u]=x)}d.length=u+1;for(let f=0,p=d.length;f<p;f++){let x=d[f];i.bufferSubData(c,x.start*h.BYTES_PER_ELEMENT,h,x.start,x.count)}l.clearUpdateRanges()}l.onUploadCallback()}function r(a){return a.isInterleavedBufferAttribute&&(a=a.data),e.get(a)}function s(a){a.isInterleavedBufferAttribute&&(a=a.data);let l=e.get(a);l&&(i.deleteBuffer(l.buffer),e.delete(a))}function o(a,l){if(a.isInterleavedBufferAttribute&&(a=a.data),a.isGLBufferAttribute){let h=e.get(a);(!h||h.version<a.version)&&e.set(a,{buffer:a.buffer,type:a.type,bytesPerElement:a.elementSize,version:a.version});return}let c=e.get(a);if(c===void 0)e.set(a,t(a,l));else if(c.version<a.version){if(c.size!==a.array.byteLength)throw new Error("THREE.WebGLAttributes: The size of the buffer attribute's array buffer does not match the original size. Resizing buffer attributes is not supported.");n(c.buffer,a,l),c.version=a.version}}return{get:r,remove:s,update:o}}var wb=`#ifdef USE_ALPHAHASH
	if ( diffuseColor.a < getAlphaHashThreshold( vPosition ) ) discard;
#endif`,Ab=`#ifdef USE_ALPHAHASH
	const float ALPHA_HASH_SCALE = 0.05;
	float hash2D( vec2 value ) {
		return fract( 1.0e4 * sin( 17.0 * value.x + 0.1 * value.y ) * ( 0.1 + abs( sin( 13.0 * value.y + value.x ) ) ) );
	}
	float hash3D( vec3 value ) {
		return hash2D( vec2( hash2D( value.xy ), value.z ) );
	}
	float getAlphaHashThreshold( vec3 position ) {
		float maxDeriv = max(
			length( dFdx( position.xyz ) ),
			length( dFdy( position.xyz ) )
		);
		float pixScale = 1.0 / ( ALPHA_HASH_SCALE * maxDeriv );
		vec2 pixScales = vec2(
			exp2( floor( log2( pixScale ) ) ),
			exp2( ceil( log2( pixScale ) ) )
		);
		vec2 alpha = vec2(
			hash3D( floor( pixScales.x * position.xyz ) ),
			hash3D( floor( pixScales.y * position.xyz ) )
		);
		float lerpFactor = fract( log2( pixScale ) );
		float x = ( 1.0 - lerpFactor ) * alpha.x + lerpFactor * alpha.y;
		float a = min( lerpFactor, 1.0 - lerpFactor );
		vec3 cases = vec3(
			x * x / ( 2.0 * a * ( 1.0 - a ) ),
			( x - 0.5 * a ) / ( 1.0 - a ),
			1.0 - ( ( 1.0 - x ) * ( 1.0 - x ) / ( 2.0 * a * ( 1.0 - a ) ) )
		);
		float threshold = ( x < ( 1.0 - a ) )
			? ( ( x < a ) ? cases.x : cases.y )
			: cases.z;
		return clamp( threshold , 1.0e-6, 1.0 );
	}
#endif`,Rb=`#ifdef USE_ALPHAMAP
	diffuseColor.a *= texture2D( alphaMap, vAlphaMapUv ).g;
#endif`,Cb=`#ifdef USE_ALPHAMAP
	uniform sampler2D alphaMap;
#endif`,Pb=`#ifdef USE_ALPHATEST
	#ifdef ALPHA_TO_COVERAGE
	diffuseColor.a = smoothstep( alphaTest, alphaTest + fwidth( diffuseColor.a ), diffuseColor.a );
	if ( diffuseColor.a == 0.0 ) discard;
	#else
	if ( diffuseColor.a < alphaTest ) discard;
	#endif
#endif`,Lb=`#ifdef USE_ALPHATEST
	uniform float alphaTest;
#endif`,Ib=`#ifdef USE_AOMAP
	float ambientOcclusion = ( texture2D( aoMap, vAoMapUv ).r - 1.0 ) * aoMapIntensity + 1.0;
	reflectedLight.indirectDiffuse *= ambientOcclusion;
	#if defined( USE_CLEARCOAT ) 
		clearcoatSpecularIndirect *= ambientOcclusion;
	#endif
	#if defined( USE_SHEEN ) 
		sheenSpecularIndirect *= ambientOcclusion;
	#endif
	#if defined( USE_ENVMAP ) && defined( STANDARD )
		float dotNV = saturate( dot( geometryNormal, geometryViewDir ) );
		reflectedLight.indirectSpecular *= computeSpecularOcclusion( dotNV, ambientOcclusion, material.roughness );
	#endif
#endif`,Db=`#ifdef USE_AOMAP
	uniform sampler2D aoMap;
	uniform float aoMapIntensity;
#endif`,Bb=`#ifdef USE_BATCHING
	#if ! defined( GL_ANGLE_multi_draw )
	#define gl_DrawID _gl_DrawID
	uniform int _gl_DrawID;
	#endif
	uniform highp sampler2D batchingTexture;
	uniform highp usampler2D batchingIdTexture;
	mat4 getBatchingMatrix( const in float i ) {
		int size = textureSize( batchingTexture, 0 ).x;
		int j = int( i ) * 4;
		int x = j % size;
		int y = j / size;
		vec4 v1 = texelFetch( batchingTexture, ivec2( x, y ), 0 );
		vec4 v2 = texelFetch( batchingTexture, ivec2( x + 1, y ), 0 );
		vec4 v3 = texelFetch( batchingTexture, ivec2( x + 2, y ), 0 );
		vec4 v4 = texelFetch( batchingTexture, ivec2( x + 3, y ), 0 );
		return mat4( v1, v2, v3, v4 );
	}
	float getIndirectIndex( const in int i ) {
		int size = textureSize( batchingIdTexture, 0 ).x;
		int x = i % size;
		int y = i / size;
		return float( texelFetch( batchingIdTexture, ivec2( x, y ), 0 ).r );
	}
#endif
#ifdef USE_BATCHING_COLOR
	uniform sampler2D batchingColorTexture;
	vec4 getBatchingColor( const in float i ) {
		int size = textureSize( batchingColorTexture, 0 ).x;
		int j = int( i );
		int x = j % size;
		int y = j / size;
		return texelFetch( batchingColorTexture, ivec2( x, y ), 0 );
	}
#endif`,Fb=`#ifdef USE_BATCHING
	mat4 batchingMatrix = getBatchingMatrix( getIndirectIndex( gl_DrawID ) );
#endif`,Nb=`vec3 transformed = vec3( position );
#ifdef USE_ALPHAHASH
	vPosition = vec3( position );
#endif`,Ob=`vec3 objectNormal = vec3( normal );
#ifdef USE_TANGENT
	vec3 objectTangent = vec3( tangent.xyz );
#endif`,Ub=`float G_BlinnPhong_Implicit( ) {
	return 0.25;
}
float D_BlinnPhong( const in float shininess, const in float dotNH ) {
	return RECIPROCAL_PI * ( shininess * 0.5 + 1.0 ) * pow( dotNH, shininess );
}
vec3 BRDF_BlinnPhong( const in vec3 lightDir, const in vec3 viewDir, const in vec3 normal, const in vec3 specularColor, const in float shininess ) {
	vec3 halfDir = normalize( lightDir + viewDir );
	float dotNH = saturate( dot( normal, halfDir ) );
	float dotVH = saturate( dot( viewDir, halfDir ) );
	vec3 F = F_Schlick( specularColor, 1.0, dotVH );
	float G = G_BlinnPhong_Implicit( );
	float D = D_BlinnPhong( shininess, dotNH );
	return F * ( G * D );
} // validated`,Hb=`#ifdef USE_IRIDESCENCE
	const mat3 XYZ_TO_REC709 = mat3(
		 3.2404542, -0.9692660,  0.0556434,
		-1.5371385,  1.8760108, -0.2040259,
		-0.4985314,  0.0415560,  1.0572252
	);
	vec3 Fresnel0ToIor( vec3 fresnel0 ) {
		vec3 sqrtF0 = sqrt( fresnel0 );
		return ( vec3( 1.0 ) + sqrtF0 ) / ( vec3( 1.0 ) - sqrtF0 );
	}
	vec3 IorToFresnel0( vec3 transmittedIor, float incidentIor ) {
		return pow2( ( transmittedIor - vec3( incidentIor ) ) / ( transmittedIor + vec3( incidentIor ) ) );
	}
	float IorToFresnel0( float transmittedIor, float incidentIor ) {
		return pow2( ( transmittedIor - incidentIor ) / ( transmittedIor + incidentIor ));
	}
	vec3 evalSensitivity( float OPD, vec3 shift ) {
		float phase = 2.0 * PI * OPD * 1.0e-9;
		vec3 val = vec3( 5.4856e-13, 4.4201e-13, 5.2481e-13 );
		vec3 pos = vec3( 1.6810e+06, 1.7953e+06, 2.2084e+06 );
		vec3 var = vec3( 4.3278e+09, 9.3046e+09, 6.6121e+09 );
		vec3 xyz = val * sqrt( 2.0 * PI * var ) * cos( pos * phase + shift ) * exp( - pow2( phase ) * var );
		xyz.x += 9.7470e-14 * sqrt( 2.0 * PI * 4.5282e+09 ) * cos( 2.2399e+06 * phase + shift[ 0 ] ) * exp( - 4.5282e+09 * pow2( phase ) );
		xyz /= 1.0685e-7;
		vec3 rgb = XYZ_TO_REC709 * xyz;
		return rgb;
	}
	vec3 evalIridescence( float outsideIOR, float eta2, float cosTheta1, float thinFilmThickness, vec3 baseF0 ) {
		vec3 I;
		float iridescenceIOR = mix( outsideIOR, eta2, smoothstep( 0.0, 0.03, thinFilmThickness ) );
		float sinTheta2Sq = pow2( outsideIOR / iridescenceIOR ) * ( 1.0 - pow2( cosTheta1 ) );
		float cosTheta2Sq = 1.0 - sinTheta2Sq;
		if ( cosTheta2Sq < 0.0 ) {
			return vec3( 1.0 );
		}
		float cosTheta2 = sqrt( cosTheta2Sq );
		float R0 = IorToFresnel0( iridescenceIOR, outsideIOR );
		float R12 = F_Schlick( R0, 1.0, cosTheta1 );
		float T121 = 1.0 - R12;
		float phi12 = 0.0;
		if ( iridescenceIOR < outsideIOR ) phi12 = PI;
		float phi21 = PI - phi12;
		vec3 baseIOR = Fresnel0ToIor( clamp( baseF0, 0.0, 0.9999 ) );		vec3 R1 = IorToFresnel0( baseIOR, iridescenceIOR );
		vec3 R23 = F_Schlick( R1, 1.0, cosTheta2 );
		vec3 phi23 = vec3( 0.0 );
		if ( baseIOR[ 0 ] < iridescenceIOR ) phi23[ 0 ] = PI;
		if ( baseIOR[ 1 ] < iridescenceIOR ) phi23[ 1 ] = PI;
		if ( baseIOR[ 2 ] < iridescenceIOR ) phi23[ 2 ] = PI;
		float OPD = 2.0 * iridescenceIOR * thinFilmThickness * cosTheta2;
		vec3 phi = vec3( phi21 ) + phi23;
		vec3 R123 = clamp( R12 * R23, 1e-5, 0.9999 );
		vec3 r123 = sqrt( R123 );
		vec3 Rs = pow2( T121 ) * R23 / ( vec3( 1.0 ) - R123 );
		vec3 C0 = R12 + Rs;
		I = C0;
		vec3 Cm = Rs - T121;
		for ( int m = 1; m <= 2; ++ m ) {
			Cm *= r123;
			vec3 Sm = 2.0 * evalSensitivity( float( m ) * OPD, float( m ) * phi );
			I += Cm * Sm;
		}
		return max( I, vec3( 0.0 ) );
	}
#endif`,zb=`#ifdef USE_BUMPMAP
	uniform sampler2D bumpMap;
	uniform float bumpScale;
	vec2 dHdxy_fwd() {
		vec2 dSTdx = dFdx( vBumpMapUv );
		vec2 dSTdy = dFdy( vBumpMapUv );
		float Hll = bumpScale * texture2D( bumpMap, vBumpMapUv ).x;
		float dBx = bumpScale * texture2D( bumpMap, vBumpMapUv + dSTdx ).x - Hll;
		float dBy = bumpScale * texture2D( bumpMap, vBumpMapUv + dSTdy ).x - Hll;
		return vec2( dBx, dBy );
	}
	vec3 perturbNormalArb( vec3 surf_pos, vec3 surf_norm, vec2 dHdxy, float faceDirection ) {
		vec3 vSigmaX = normalize( dFdx( surf_pos.xyz ) );
		vec3 vSigmaY = normalize( dFdy( surf_pos.xyz ) );
		vec3 vN = surf_norm;
		vec3 R1 = cross( vSigmaY, vN );
		vec3 R2 = cross( vN, vSigmaX );
		float fDet = dot( vSigmaX, R1 ) * faceDirection;
		vec3 vGrad = sign( fDet ) * ( dHdxy.x * R1 + dHdxy.y * R2 );
		return normalize( abs( fDet ) * surf_norm - vGrad );
	}
#endif`,kb=`#if NUM_CLIPPING_PLANES > 0
	vec4 plane;
	#ifdef ALPHA_TO_COVERAGE
		float distanceToPlane, distanceGradient;
		float clipOpacity = 1.0;
		#pragma unroll_loop_start
		for ( int i = 0; i < UNION_CLIPPING_PLANES; i ++ ) {
			plane = clippingPlanes[ i ];
			distanceToPlane = - dot( vClipPosition, plane.xyz ) + plane.w;
			distanceGradient = fwidth( distanceToPlane ) / 2.0;
			clipOpacity *= smoothstep( - distanceGradient, distanceGradient, distanceToPlane );
			if ( clipOpacity == 0.0 ) discard;
		}
		#pragma unroll_loop_end
		#if UNION_CLIPPING_PLANES < NUM_CLIPPING_PLANES
			float unionClipOpacity = 1.0;
			#pragma unroll_loop_start
			for ( int i = UNION_CLIPPING_PLANES; i < NUM_CLIPPING_PLANES; i ++ ) {
				plane = clippingPlanes[ i ];
				distanceToPlane = - dot( vClipPosition, plane.xyz ) + plane.w;
				distanceGradient = fwidth( distanceToPlane ) / 2.0;
				unionClipOpacity *= 1.0 - smoothstep( - distanceGradient, distanceGradient, distanceToPlane );
			}
			#pragma unroll_loop_end
			clipOpacity *= 1.0 - unionClipOpacity;
		#endif
		diffuseColor.a *= clipOpacity;
		if ( diffuseColor.a == 0.0 ) discard;
	#else
		#pragma unroll_loop_start
		for ( int i = 0; i < UNION_CLIPPING_PLANES; i ++ ) {
			plane = clippingPlanes[ i ];
			if ( dot( vClipPosition, plane.xyz ) > plane.w ) discard;
		}
		#pragma unroll_loop_end
		#if UNION_CLIPPING_PLANES < NUM_CLIPPING_PLANES
			bool clipped = true;
			#pragma unroll_loop_start
			for ( int i = UNION_CLIPPING_PLANES; i < NUM_CLIPPING_PLANES; i ++ ) {
				plane = clippingPlanes[ i ];
				clipped = ( dot( vClipPosition, plane.xyz ) > plane.w ) && clipped;
			}
			#pragma unroll_loop_end
			if ( clipped ) discard;
		#endif
	#endif
#endif`,Gb=`#if NUM_CLIPPING_PLANES > 0
	varying vec3 vClipPosition;
	uniform vec4 clippingPlanes[ NUM_CLIPPING_PLANES ];
#endif`,Vb=`#if NUM_CLIPPING_PLANES > 0
	varying vec3 vClipPosition;
#endif`,Wb=`#if NUM_CLIPPING_PLANES > 0
	vClipPosition = - mvPosition.xyz;
#endif`,Xb=`#if defined( USE_COLOR ) || defined( USE_COLOR_ALPHA )
	diffuseColor *= vColor;
#endif`,Yb=`#if defined( USE_COLOR ) || defined( USE_COLOR_ALPHA )
	varying vec4 vColor;
#endif`,Kb=`#if defined( USE_COLOR ) || defined( USE_COLOR_ALPHA ) || defined( USE_INSTANCING_COLOR ) || defined( USE_BATCHING_COLOR )
	varying vec4 vColor;
#endif`,qb=`#if defined( USE_COLOR ) || defined( USE_COLOR_ALPHA ) || defined( USE_INSTANCING_COLOR ) || defined( USE_BATCHING_COLOR )
	vColor = vec4( 1.0 );
#endif
#ifdef USE_COLOR_ALPHA
	vColor *= color;
#elif defined( USE_COLOR )
	vColor.rgb *= color;
#endif
#ifdef USE_INSTANCING_COLOR
	vColor.rgb *= instanceColor.rgb;
#endif
#ifdef USE_BATCHING_COLOR
	vColor *= getBatchingColor( getIndirectIndex( gl_DrawID ) );
#endif`,Zb=`#define PI 3.141592653589793
#define PI2 6.283185307179586
#define PI_HALF 1.5707963267948966
#define RECIPROCAL_PI 0.3183098861837907
#define RECIPROCAL_PI2 0.15915494309189535
#define EPSILON 1e-6
#ifndef saturate
#define saturate( a ) clamp( a, 0.0, 1.0 )
#endif
#define whiteComplement( a ) ( 1.0 - saturate( a ) )
float pow2( const in float x ) { return x*x; }
vec3 pow2( const in vec3 x ) { return x*x; }
float pow3( const in float x ) { return x*x*x; }
float pow4( const in float x ) { float x2 = x*x; return x2*x2; }
float max3( const in vec3 v ) { return max( max( v.x, v.y ), v.z ); }
float average( const in vec3 v ) { return dot( v, vec3( 0.3333333 ) ); }
highp float rand( const in vec2 uv ) {
	const highp float a = 12.9898, b = 78.233, c = 43758.5453;
	highp float dt = dot( uv.xy, vec2( a,b ) ), sn = mod( dt, PI );
	return fract( sin( sn ) * c );
}
#ifdef HIGH_PRECISION
	float precisionSafeLength( vec3 v ) { return length( v ); }
#else
	float precisionSafeLength( vec3 v ) {
		float maxComponent = max3( abs( v ) );
		return length( v / maxComponent ) * maxComponent;
	}
#endif
struct IncidentLight {
	vec3 color;
	vec3 direction;
	bool visible;
};
struct ReflectedLight {
	vec3 directDiffuse;
	vec3 directSpecular;
	vec3 indirectDiffuse;
	vec3 indirectSpecular;
};
#ifdef USE_ALPHAHASH
	varying vec3 vPosition;
#endif
vec3 transformDirection( in vec3 dir, in mat4 matrix ) {
	return normalize( ( matrix * vec4( dir, 0.0 ) ).xyz );
}
#define inverseTransformDirection transformDirectionByInverseViewMatrix
vec3 transformNormalByInverseViewMatrix( in vec3 normal, in mat4 viewMatrix ) {
	return normalize( ( vec4( normal, 0.0 ) * viewMatrix ).xyz );
}
vec3 transformDirectionByInverseViewMatrix( in vec3 dir, in mat4 viewMatrix ) {
	return normalize( ( vec4( dir, 0.0 ) * viewMatrix ).xyz );
}
bool isPerspectiveMatrix( mat4 m ) {
	return m[ 2 ][ 3 ] == - 1.0;
}
vec2 equirectUv( in vec3 dir ) {
	float u = atan( dir.z, dir.x ) * RECIPROCAL_PI2 + 0.5;
	float v = asin( clamp( dir.y, - 1.0, 1.0 ) ) * RECIPROCAL_PI + 0.5;
	return vec2( u, v );
}
vec3 BRDF_Lambert( const in vec3 diffuseColor ) {
	return RECIPROCAL_PI * diffuseColor;
}
vec3 F_Schlick( const in vec3 f0, const in float f90, const in float dotVH ) {
	float fresnel = exp2( ( - 5.55473 * dotVH - 6.98316 ) * dotVH );
	return f0 * ( 1.0 - fresnel ) + ( f90 * fresnel );
}
float F_Schlick( const in float f0, const in float f90, const in float dotVH ) {
	float fresnel = exp2( ( - 5.55473 * dotVH - 6.98316 ) * dotVH );
	return f0 * ( 1.0 - fresnel ) + ( f90 * fresnel );
} // validated`,jb=`#ifdef ENVMAP_TYPE_CUBE_UV
	#define cubeUV_minMipLevel 4.0
	#define cubeUV_minTileSize 16.0
	float getFace( vec3 direction ) {
		vec3 absDirection = abs( direction );
		float face = - 1.0;
		if ( absDirection.x > absDirection.z ) {
			if ( absDirection.x > absDirection.y )
				face = direction.x > 0.0 ? 0.0 : 3.0;
			else
				face = direction.y > 0.0 ? 1.0 : 4.0;
		} else {
			if ( absDirection.z > absDirection.y )
				face = direction.z > 0.0 ? 2.0 : 5.0;
			else
				face = direction.y > 0.0 ? 1.0 : 4.0;
		}
		return face;
	}
	vec2 getUV( vec3 direction, float face ) {
		vec2 uv;
		if ( face == 0.0 ) {
			uv = vec2( direction.z, direction.y ) / abs( direction.x );
		} else if ( face == 1.0 ) {
			uv = vec2( - direction.x, - direction.z ) / abs( direction.y );
		} else if ( face == 2.0 ) {
			uv = vec2( - direction.x, direction.y ) / abs( direction.z );
		} else if ( face == 3.0 ) {
			uv = vec2( - direction.z, direction.y ) / abs( direction.x );
		} else if ( face == 4.0 ) {
			uv = vec2( - direction.x, direction.z ) / abs( direction.y );
		} else {
			uv = vec2( direction.x, direction.y ) / abs( direction.z );
		}
		return 0.5 * ( uv + 1.0 );
	}
	vec3 bilinearCubeUV( sampler2D envMap, vec3 direction, float mipInt ) {
		float face = getFace( direction );
		float filterInt = max( cubeUV_minMipLevel - mipInt, 0.0 );
		mipInt = max( mipInt, cubeUV_minMipLevel );
		float faceSize = exp2( mipInt );
		highp vec2 uv = getUV( direction, face ) * ( faceSize - 2.0 ) + 1.0;
		if ( face > 2.0 ) {
			uv.y += faceSize;
			face -= 3.0;
		}
		uv.x += face * faceSize;
		uv.x += filterInt * 3.0 * cubeUV_minTileSize;
		uv.y += 4.0 * ( exp2( CUBEUV_MAX_MIP ) - faceSize );
		uv.x *= CUBEUV_TEXEL_WIDTH;
		uv.y *= CUBEUV_TEXEL_HEIGHT;
		#ifdef texture2DGradEXT
			return texture2DGradEXT( envMap, uv, vec2( 0.0 ), vec2( 0.0 ) ).rgb;
		#else
			return texture2D( envMap, uv ).rgb;
		#endif
	}
	#define cubeUV_r0 1.0
	#define cubeUV_m0 - 2.0
	#define cubeUV_r1 0.8
	#define cubeUV_m1 - 1.0
	#define cubeUV_r4 0.4
	#define cubeUV_m4 2.0
	#define cubeUV_r5 0.305
	#define cubeUV_m5 3.0
	#define cubeUV_r6 0.21
	#define cubeUV_m6 4.0
	float roughnessToMip( float roughness ) {
		float mip = 0.0;
		if ( roughness >= cubeUV_r1 ) {
			mip = ( cubeUV_r0 - roughness ) * ( cubeUV_m1 - cubeUV_m0 ) / ( cubeUV_r0 - cubeUV_r1 ) + cubeUV_m0;
		} else if ( roughness >= cubeUV_r4 ) {
			mip = ( cubeUV_r1 - roughness ) * ( cubeUV_m4 - cubeUV_m1 ) / ( cubeUV_r1 - cubeUV_r4 ) + cubeUV_m1;
		} else if ( roughness >= cubeUV_r5 ) {
			mip = ( cubeUV_r4 - roughness ) * ( cubeUV_m5 - cubeUV_m4 ) / ( cubeUV_r4 - cubeUV_r5 ) + cubeUV_m4;
		} else if ( roughness >= cubeUV_r6 ) {
			mip = ( cubeUV_r5 - roughness ) * ( cubeUV_m6 - cubeUV_m5 ) / ( cubeUV_r5 - cubeUV_r6 ) + cubeUV_m5;
		} else {
			mip = - 2.0 * log2( 1.16 * roughness );		}
		return mip;
	}
	vec4 textureCubeUV( sampler2D envMap, vec3 sampleDir, float roughness ) {
		float mip = clamp( roughnessToMip( roughness ), cubeUV_m0, CUBEUV_MAX_MIP );
		float mipF = fract( mip );
		float mipInt = floor( mip );
		vec3 color0 = bilinearCubeUV( envMap, sampleDir, mipInt );
		if ( mipF == 0.0 ) {
			return vec4( color0, 1.0 );
		} else {
			vec3 color1 = bilinearCubeUV( envMap, sampleDir, mipInt + 1.0 );
			return vec4( mix( color0, color1, mipF ), 1.0 );
		}
	}
#endif`,Jb=`vec3 transformedNormal = objectNormal;
#ifdef USE_TANGENT
	vec3 transformedTangent = objectTangent;
#endif
#ifdef USE_BATCHING
	mat3 bm = mat3( batchingMatrix );
	transformedNormal /= vec3( dot( bm[ 0 ], bm[ 0 ] ), dot( bm[ 1 ], bm[ 1 ] ), dot( bm[ 2 ], bm[ 2 ] ) );
	transformedNormal = bm * transformedNormal;
	#ifdef USE_TANGENT
		transformedTangent = bm * transformedTangent;
	#endif
#endif
#ifdef USE_INSTANCING
	mat3 im = mat3( instanceMatrix );
	transformedNormal /= vec3( dot( im[ 0 ], im[ 0 ] ), dot( im[ 1 ], im[ 1 ] ), dot( im[ 2 ], im[ 2 ] ) );
	transformedNormal = im * transformedNormal;
	#ifdef USE_TANGENT
		transformedTangent = im * transformedTangent;
	#endif
#endif
transformedNormal = normalMatrix * transformedNormal;
#ifdef FLIP_SIDED
	transformedNormal = - transformedNormal;
#endif
#ifdef USE_TANGENT
	transformedTangent = ( modelViewMatrix * vec4( transformedTangent, 0.0 ) ).xyz;
#endif`,Qb=`#ifdef USE_DISPLACEMENTMAP
	uniform sampler2D displacementMap;
	uniform float displacementScale;
	uniform float displacementBias;
#endif`,$b=`#ifdef USE_DISPLACEMENTMAP
	transformed += normalize( objectNormal ) * ( texture2D( displacementMap, vDisplacementMapUv ).x * displacementScale + displacementBias );
#endif`,eM=`#ifdef USE_EMISSIVEMAP
	vec4 emissiveColor = texture2D( emissiveMap, vEmissiveMapUv );
	#ifdef DECODE_VIDEO_TEXTURE_EMISSIVE
		emissiveColor = sRGBTransferEOTF( emissiveColor );
	#endif
	totalEmissiveRadiance *= emissiveColor.rgb;
#endif`,tM=`#ifdef USE_EMISSIVEMAP
	uniform sampler2D emissiveMap;
#endif`,nM="gl_FragColor = linearToOutputTexel( gl_FragColor );",iM=`vec4 LinearTransferOETF( in vec4 value ) {
	return value;
}
vec4 sRGBTransferEOTF( in vec4 value ) {
	return vec4( mix( pow( value.rgb * 0.9478672986 + vec3( 0.0521327014 ), vec3( 2.4 ) ), value.rgb * 0.0773993808, vec3( lessThanEqual( value.rgb, vec3( 0.04045 ) ) ) ), value.a );
}
vec4 sRGBTransferOETF( in vec4 value ) {
	return vec4( mix( pow( value.rgb, vec3( 0.41666 ) ) * 1.055 - vec3( 0.055 ), value.rgb * 12.92, vec3( lessThanEqual( value.rgb, vec3( 0.0031308 ) ) ) ), value.a );
}`,rM=`#ifdef USE_ENVMAP
	#ifdef ENV_WORLDPOS
		vec3 cameraToFrag;
		if ( isOrthographic ) {
			cameraToFrag = normalize( vec3( - viewMatrix[ 0 ][ 2 ], - viewMatrix[ 1 ][ 2 ], - viewMatrix[ 2 ][ 2 ] ) );
		} else {
			cameraToFrag = normalize( vWorldPosition - cameraPosition );
		}
		vec3 worldNormal = transformNormalByInverseViewMatrix( normal, viewMatrix );
		#ifdef ENVMAP_MODE_REFLECTION
			vec3 reflectVec = reflect( cameraToFrag, worldNormal );
		#else
			vec3 reflectVec = refract( cameraToFrag, worldNormal, refractionRatio );
		#endif
	#else
		vec3 reflectVec = vReflect;
	#endif
	#ifdef ENVMAP_TYPE_CUBE
		vec4 envColor = textureCube( envMap, envMapRotation * reflectVec );
		#ifdef ENVMAP_BLENDING_MULTIPLY
			outgoingLight = mix( outgoingLight, outgoingLight * envColor.xyz, specularStrength * reflectivity );
		#elif defined( ENVMAP_BLENDING_MIX )
			outgoingLight = mix( outgoingLight, envColor.xyz, specularStrength * reflectivity );
		#elif defined( ENVMAP_BLENDING_ADD )
			outgoingLight += envColor.xyz * specularStrength * reflectivity;
		#endif
	#endif
#endif`,sM=`#ifdef USE_ENVMAP
	uniform float envMapIntensity;
	uniform mat3 envMapRotation;
	#ifdef ENVMAP_TYPE_CUBE
		uniform samplerCube envMap;
	#else
		uniform sampler2D envMap;
	#endif
#endif`,oM=`#ifdef USE_ENVMAP
	uniform float reflectivity;
	#if defined( USE_BUMPMAP ) || defined( USE_NORMALMAP ) || defined( PHONG ) || defined( LAMBERT )
		#define ENV_WORLDPOS
	#endif
	#ifdef ENV_WORLDPOS
		varying vec3 vWorldPosition;
		uniform float refractionRatio;
	#else
		varying vec3 vReflect;
	#endif
#endif`,aM=`#ifdef USE_ENVMAP
	#if defined( USE_BUMPMAP ) || defined( USE_NORMALMAP ) || defined( PHONG ) || defined( LAMBERT )
		#define ENV_WORLDPOS
	#endif
	#ifdef ENV_WORLDPOS
		
		varying vec3 vWorldPosition;
	#else
		varying vec3 vReflect;
		uniform float refractionRatio;
	#endif
#endif`,lM=`#ifdef USE_ENVMAP
	#ifdef ENV_WORLDPOS
		vWorldPosition = worldPosition.xyz;
	#else
		vec3 cameraToVertex;
		if ( isOrthographic ) {
			cameraToVertex = normalize( vec3( - viewMatrix[ 0 ][ 2 ], - viewMatrix[ 1 ][ 2 ], - viewMatrix[ 2 ][ 2 ] ) );
		} else {
			cameraToVertex = normalize( worldPosition.xyz - cameraPosition );
		}
		vec3 worldNormal = transformNormalByInverseViewMatrix( transformedNormal, viewMatrix );
		#ifdef ENVMAP_MODE_REFLECTION
			vReflect = reflect( cameraToVertex, worldNormal );
		#else
			vReflect = refract( cameraToVertex, worldNormal, refractionRatio );
		#endif
	#endif
#endif`,cM=`#ifdef USE_FOG
	vFogDepth = - mvPosition.z;
#endif`,hM=`#ifdef USE_FOG
	varying float vFogDepth;
#endif`,uM=`#ifdef USE_FOG
	#ifdef FOG_EXP2
		float fogFactor = 1.0 - exp( - fogDensity * fogDensity * vFogDepth * vFogDepth );
	#else
		float fogFactor = smoothstep( fogNear, fogFar, vFogDepth );
	#endif
	gl_FragColor.rgb = mix( gl_FragColor.rgb, fogColor, fogFactor );
#endif`,dM=`#ifdef USE_FOG
	uniform vec3 fogColor;
	varying float vFogDepth;
	#ifdef FOG_EXP2
		uniform float fogDensity;
	#else
		uniform float fogNear;
		uniform float fogFar;
	#endif
#endif`,fM=`#ifdef USE_GRADIENTMAP
	uniform sampler2D gradientMap;
#endif
vec3 getGradientIrradiance( vec3 normal, vec3 lightDirection ) {
	float dotNL = dot( normal, lightDirection );
	vec2 coord = vec2( dotNL * 0.5 + 0.5, 0.0 );
	#ifdef USE_GRADIENTMAP
		return vec3( texture2D( gradientMap, coord ).r );
	#else
		vec2 fw = fwidth( coord ) * 0.5;
		return mix( vec3( 0.7 ), vec3( 1.0 ), smoothstep( 0.7 - fw.x, 0.7 + fw.x, coord.x ) );
	#endif
}`,pM=`#ifdef USE_LIGHTMAP
	uniform sampler2D lightMap;
	uniform float lightMapIntensity;
#endif`,mM=`LambertMaterial material;
material.diffuseColor = diffuseColor.rgb;
material.specularStrength = specularStrength;`,gM=`varying vec3 vViewPosition;
struct LambertMaterial {
	vec3 diffuseColor;
	float specularStrength;
};
void RE_Direct_Lambert( const in IncidentLight directLight, const in vec3 geometryPosition, const in vec3 geometryNormal, const in vec3 geometryViewDir, const in vec3 geometryClearcoatNormal, const in LambertMaterial material, inout ReflectedLight reflectedLight ) {
	float dotNL = saturate( dot( geometryNormal, directLight.direction ) );
	vec3 irradiance = dotNL * directLight.color;
	reflectedLight.directDiffuse += irradiance * BRDF_Lambert( material.diffuseColor );
}
void RE_IndirectDiffuse_Lambert( const in vec3 irradiance, const in vec3 geometryPosition, const in vec3 geometryNormal, const in vec3 geometryViewDir, const in vec3 geometryClearcoatNormal, const in LambertMaterial material, inout ReflectedLight reflectedLight ) {
	reflectedLight.indirectDiffuse += irradiance * BRDF_Lambert( material.diffuseColor );
}
#define RE_Direct				RE_Direct_Lambert
#define RE_IndirectDiffuse		RE_IndirectDiffuse_Lambert`,xM=`uniform bool receiveShadow;
uniform vec3 ambientLightColor;
#if defined( USE_LIGHT_PROBES )
	uniform vec3 lightProbe[ 9 ];
#endif
vec3 shGetIrradianceAt( in vec3 normal, in vec3 shCoefficients[ 9 ] ) {
	float x = normal.x, y = normal.y, z = normal.z;
	vec3 result = shCoefficients[ 0 ] * 0.886227;
	result += shCoefficients[ 1 ] * 2.0 * 0.511664 * y;
	result += shCoefficients[ 2 ] * 2.0 * 0.511664 * z;
	result += shCoefficients[ 3 ] * 2.0 * 0.511664 * x;
	result += shCoefficients[ 4 ] * 2.0 * 0.429043 * x * y;
	result += shCoefficients[ 5 ] * 2.0 * 0.429043 * y * z;
	result += shCoefficients[ 6 ] * ( 0.743125 * z * z - 0.247708 );
	result += shCoefficients[ 7 ] * 2.0 * 0.429043 * x * z;
	result += shCoefficients[ 8 ] * 0.429043 * ( x * x - y * y );
	return result;
}
vec3 getLightProbeIrradiance( const in vec3 lightProbe[ 9 ], const in vec3 normal ) {
	vec3 worldNormal = transformNormalByInverseViewMatrix( normal, viewMatrix );
	vec3 irradiance = shGetIrradianceAt( worldNormal, lightProbe );
	return irradiance;
}
vec3 getAmbientLightIrradiance( const in vec3 ambientLightColor ) {
	vec3 irradiance = ambientLightColor;
	return irradiance;
}
float getDistanceAttenuation( const in float lightDistance, const in float cutoffDistance, const in float decayExponent ) {
	float distanceFalloff = 1.0 / max( pow( lightDistance, decayExponent ), 0.01 );
	if ( cutoffDistance > 0.0 ) {
		distanceFalloff *= pow2( saturate( 1.0 - pow4( lightDistance / cutoffDistance ) ) );
	}
	return distanceFalloff;
}
float getSpotAttenuation( const in float coneCosine, const in float penumbraCosine, const in float angleCosine ) {
	return smoothstep( coneCosine, penumbraCosine, angleCosine );
}
#if NUM_DIR_LIGHTS > 0
	struct DirectionalLight {
		vec3 direction;
		vec3 color;
	};
	uniform DirectionalLight directionalLights[ NUM_DIR_LIGHTS ];
	void getDirectionalLightInfo( const in DirectionalLight directionalLight, out IncidentLight light ) {
		light.color = directionalLight.color;
		light.direction = directionalLight.direction;
		light.visible = true;
	}
#endif
#if NUM_POINT_LIGHTS > 0
	struct PointLight {
		vec3 position;
		vec3 color;
		float distance;
		float decay;
	};
	uniform PointLight pointLights[ NUM_POINT_LIGHTS ];
	void getPointLightInfo( const in PointLight pointLight, const in vec3 geometryPosition, out IncidentLight light ) {
		vec3 lVector = pointLight.position - geometryPosition;
		light.direction = normalize( lVector );
		float lightDistance = length( lVector );
		light.color = pointLight.color;
		light.color *= getDistanceAttenuation( lightDistance, pointLight.distance, pointLight.decay );
		light.visible = ( light.color != vec3( 0.0 ) );
	}
#endif
#if NUM_SPOT_LIGHTS > 0
	struct SpotLight {
		vec3 position;
		vec3 direction;
		vec3 color;
		float distance;
		float decay;
		float coneCos;
		float penumbraCos;
	};
	uniform SpotLight spotLights[ NUM_SPOT_LIGHTS ];
	void getSpotLightInfo( const in SpotLight spotLight, const in vec3 geometryPosition, out IncidentLight light ) {
		vec3 lVector = spotLight.position - geometryPosition;
		light.direction = normalize( lVector );
		float angleCos = dot( light.direction, spotLight.direction );
		float spotAttenuation = getSpotAttenuation( spotLight.coneCos, spotLight.penumbraCos, angleCos );
		if ( spotAttenuation > 0.0 ) {
			float lightDistance = length( lVector );
			light.color = spotLight.color * spotAttenuation;
			light.color *= getDistanceAttenuation( lightDistance, spotLight.distance, spotLight.decay );
			light.visible = ( light.color != vec3( 0.0 ) );
		} else {
			light.color = vec3( 0.0 );
			light.visible = false;
		}
	}
#endif
#if NUM_RECT_AREA_LIGHTS > 0
	struct RectAreaLight {
		vec3 color;
		vec3 position;
		vec3 halfWidth;
		vec3 halfHeight;
	};
	uniform sampler2D ltc_1;	uniform sampler2D ltc_2;
	uniform RectAreaLight rectAreaLights[ NUM_RECT_AREA_LIGHTS ];
#endif
#if NUM_HEMI_LIGHTS > 0
	struct HemisphereLight {
		vec3 direction;
		vec3 skyColor;
		vec3 groundColor;
	};
	uniform HemisphereLight hemisphereLights[ NUM_HEMI_LIGHTS ];
	vec3 getHemisphereLightIrradiance( const in HemisphereLight hemiLight, const in vec3 normal ) {
		float dotNL = dot( normal, hemiLight.direction );
		float hemiDiffuseWeight = 0.5 * dotNL + 0.5;
		vec3 irradiance = mix( hemiLight.groundColor, hemiLight.skyColor, hemiDiffuseWeight );
		return irradiance;
	}
#endif
#include <lightprobes_pars_fragment>`,vM=`#ifdef USE_ENVMAP
	vec3 getIBLIrradiance( const in vec3 normal ) {
		#ifdef ENVMAP_TYPE_CUBE_UV
			vec3 worldNormal = transformNormalByInverseViewMatrix( normal, viewMatrix );
			vec4 envMapColor = textureCubeUV( envMap, envMapRotation * worldNormal, 1.0 );
			return PI * envMapColor.rgb * envMapIntensity;
		#else
			return vec3( 0.0 );
		#endif
	}
	vec3 getIBLRadiance( const in vec3 viewDir, const in vec3 normal, const in float roughness ) {
		#ifdef ENVMAP_TYPE_CUBE_UV
			vec3 reflectVec = reflect( - viewDir, normal );
			reflectVec = normalize( mix( reflectVec, normal, pow4( roughness ) ) );
			reflectVec = transformDirectionByInverseViewMatrix( reflectVec, viewMatrix );
			vec4 envMapColor = textureCubeUV( envMap, envMapRotation * reflectVec, roughness );
			return envMapColor.rgb * envMapIntensity;
		#else
			return vec3( 0.0 );
		#endif
	}
	#ifdef USE_ANISOTROPY
		vec3 getIBLAnisotropyRadiance( const in vec3 viewDir, const in vec3 normal, const in float roughness, const in vec3 bitangent, const in float anisotropy ) {
			#ifdef ENVMAP_TYPE_CUBE_UV
				vec3 bentNormal = cross( bitangent, viewDir );
				bentNormal = normalize( cross( bentNormal, bitangent ) );
				bentNormal = normalize( mix( bentNormal, normal, pow2( pow2( 1.0 - anisotropy * ( 1.0 - roughness ) ) ) ) );
				return getIBLRadiance( viewDir, bentNormal, roughness );
			#else
				return vec3( 0.0 );
			#endif
		}
	#endif
#endif`,yM=`ToonMaterial material;
material.diffuseColor = diffuseColor.rgb;`,bM=`varying vec3 vViewPosition;
struct ToonMaterial {
	vec3 diffuseColor;
};
void RE_Direct_Toon( const in IncidentLight directLight, const in vec3 geometryPosition, const in vec3 geometryNormal, const in vec3 geometryViewDir, const in vec3 geometryClearcoatNormal, const in ToonMaterial material, inout ReflectedLight reflectedLight ) {
	vec3 irradiance = getGradientIrradiance( geometryNormal, directLight.direction ) * directLight.color;
	reflectedLight.directDiffuse += irradiance * BRDF_Lambert( material.diffuseColor );
}
void RE_IndirectDiffuse_Toon( const in vec3 irradiance, const in vec3 geometryPosition, const in vec3 geometryNormal, const in vec3 geometryViewDir, const in vec3 geometryClearcoatNormal, const in ToonMaterial material, inout ReflectedLight reflectedLight ) {
	reflectedLight.indirectDiffuse += irradiance * BRDF_Lambert( material.diffuseColor );
}
#define RE_Direct				RE_Direct_Toon
#define RE_IndirectDiffuse		RE_IndirectDiffuse_Toon`,MM=`BlinnPhongMaterial material;
material.diffuseColor = diffuseColor.rgb;
material.specularColor = specular;
material.specularShininess = shininess;
material.specularStrength = specularStrength;`,SM=`varying vec3 vViewPosition;
struct BlinnPhongMaterial {
	vec3 diffuseColor;
	vec3 specularColor;
	float specularShininess;
	float specularStrength;
};
void RE_Direct_BlinnPhong( const in IncidentLight directLight, const in vec3 geometryPosition, const in vec3 geometryNormal, const in vec3 geometryViewDir, const in vec3 geometryClearcoatNormal, const in BlinnPhongMaterial material, inout ReflectedLight reflectedLight ) {
	float dotNL = saturate( dot( geometryNormal, directLight.direction ) );
	vec3 irradiance = dotNL * directLight.color;
	reflectedLight.directDiffuse += irradiance * BRDF_Lambert( material.diffuseColor );
	reflectedLight.directSpecular += irradiance * BRDF_BlinnPhong( directLight.direction, geometryViewDir, geometryNormal, material.specularColor, material.specularShininess ) * material.specularStrength;
}
void RE_IndirectDiffuse_BlinnPhong( const in vec3 irradiance, const in vec3 geometryPosition, const in vec3 geometryNormal, const in vec3 geometryViewDir, const in vec3 geometryClearcoatNormal, const in BlinnPhongMaterial material, inout ReflectedLight reflectedLight ) {
	reflectedLight.indirectDiffuse += irradiance * BRDF_Lambert( material.diffuseColor );
}
#define RE_Direct				RE_Direct_BlinnPhong
#define RE_IndirectDiffuse		RE_IndirectDiffuse_BlinnPhong`,EM=`PhysicalMaterial material;
material.diffuseColor = diffuseColor.rgb;
material.diffuseContribution = diffuseColor.rgb * ( 1.0 - metalnessFactor );
material.metalness = metalnessFactor;
vec3 dxy = max( abs( dFdx( nonPerturbedNormal ) ), abs( dFdy( nonPerturbedNormal ) ) );
float geometryRoughness = max( max( dxy.x, dxy.y ), dxy.z );
material.roughness = max( roughnessFactor, 0.0525 );material.roughness += geometryRoughness;
material.roughness = min( material.roughness, 1.0 );
#ifdef IOR
	material.ior = ior;
	#ifdef USE_SPECULAR
		float specularIntensityFactor = specularIntensity;
		vec3 specularColorFactor = specularColor;
		#ifdef USE_SPECULAR_COLORMAP
			specularColorFactor *= texture2D( specularColorMap, vSpecularColorMapUv ).rgb;
		#endif
		#ifdef USE_SPECULAR_INTENSITYMAP
			specularIntensityFactor *= texture2D( specularIntensityMap, vSpecularIntensityMapUv ).a;
		#endif
		material.specularF90 = mix( specularIntensityFactor, 1.0, metalnessFactor );
	#else
		float specularIntensityFactor = 1.0;
		vec3 specularColorFactor = vec3( 1.0 );
		material.specularF90 = 1.0;
	#endif
	material.specularColor = min( pow2( ( material.ior - 1.0 ) / ( material.ior + 1.0 ) ) * specularColorFactor, vec3( 1.0 ) ) * specularIntensityFactor;
	material.specularColorBlended = mix( material.specularColor, diffuseColor.rgb, metalnessFactor );
#else
	material.specularColor = vec3( 0.04 );
	material.specularColorBlended = mix( material.specularColor, diffuseColor.rgb, metalnessFactor );
	material.specularF90 = 1.0;
#endif
#ifdef USE_CLEARCOAT
	material.clearcoat = clearcoat;
	material.clearcoatRoughness = clearcoatRoughness;
	material.clearcoatF0 = vec3( 0.04 );
	material.clearcoatF90 = 1.0;
	#ifdef USE_CLEARCOATMAP
		material.clearcoat *= texture2D( clearcoatMap, vClearcoatMapUv ).x;
	#endif
	#ifdef USE_CLEARCOAT_ROUGHNESSMAP
		material.clearcoatRoughness *= texture2D( clearcoatRoughnessMap, vClearcoatRoughnessMapUv ).y;
	#endif
	material.clearcoat = saturate( material.clearcoat );	material.clearcoatRoughness = max( material.clearcoatRoughness, 0.0525 );
	material.clearcoatRoughness += geometryRoughness;
	material.clearcoatRoughness = min( material.clearcoatRoughness, 1.0 );
#endif
#ifdef USE_DISPERSION
	material.dispersion = dispersion;
#endif
#ifdef USE_IRIDESCENCE
	material.iridescence = iridescence;
	material.iridescenceIOR = iridescenceIOR;
	#ifdef USE_IRIDESCENCEMAP
		material.iridescence *= texture2D( iridescenceMap, vIridescenceMapUv ).r;
	#endif
	#ifdef USE_IRIDESCENCE_THICKNESSMAP
		material.iridescenceThickness = (iridescenceThicknessMaximum - iridescenceThicknessMinimum) * texture2D( iridescenceThicknessMap, vIridescenceThicknessMapUv ).g + iridescenceThicknessMinimum;
	#else
		material.iridescenceThickness = iridescenceThicknessMaximum;
	#endif
#endif
#ifdef USE_SHEEN
	material.sheenColor = sheenColor;
	#ifdef USE_SHEEN_COLORMAP
		material.sheenColor *= texture2D( sheenColorMap, vSheenColorMapUv ).rgb;
	#endif
	material.sheenRoughness = clamp( sheenRoughness, 0.0001, 1.0 );
	#ifdef USE_SHEEN_ROUGHNESSMAP
		material.sheenRoughness *= texture2D( sheenRoughnessMap, vSheenRoughnessMapUv ).a;
	#endif
#endif
#ifdef USE_ANISOTROPY
	#ifdef USE_ANISOTROPYMAP
		mat2 anisotropyMat = mat2( anisotropyVector.x, anisotropyVector.y, - anisotropyVector.y, anisotropyVector.x );
		vec3 anisotropyPolar = texture2D( anisotropyMap, vAnisotropyMapUv ).rgb;
		vec2 anisotropyV = anisotropyMat * normalize( 2.0 * anisotropyPolar.rg - vec2( 1.0 ) ) * anisotropyPolar.b;
	#else
		vec2 anisotropyV = anisotropyVector;
	#endif
	material.anisotropy = length( anisotropyV );
	if( material.anisotropy == 0.0 ) {
		anisotropyV = vec2( 1.0, 0.0 );
	} else {
		anisotropyV /= material.anisotropy;
		material.anisotropy = saturate( material.anisotropy );
	}
	material.alphaT = mix( pow2( material.roughness ), 1.0, pow2( material.anisotropy ) );
	material.anisotropyT = tbn[ 0 ] * anisotropyV.x + tbn[ 1 ] * anisotropyV.y;
	material.anisotropyB = tbn[ 1 ] * anisotropyV.x - tbn[ 0 ] * anisotropyV.y;
#endif`,_M=`uniform sampler2D dfgLUT;
struct PhysicalMaterial {
	vec3 diffuseColor;
	vec3 diffuseContribution;
	vec3 specularColor;
	vec3 specularColorBlended;
	float roughness;
	float metalness;
	float specularF90;
	float dispersion;
	#ifdef USE_CLEARCOAT
		float clearcoat;
		float clearcoatRoughness;
		vec3 clearcoatF0;
		float clearcoatF90;
	#endif
	#ifdef USE_IRIDESCENCE
		float iridescence;
		float iridescenceIOR;
		float iridescenceThickness;
		vec3 iridescenceFresnel;
		vec3 iridescenceF0;
		vec3 iridescenceFresnelDielectric;
		vec3 iridescenceFresnelMetallic;
	#endif
	#ifdef USE_SHEEN
		vec3 sheenColor;
		float sheenRoughness;
	#endif
	#ifdef IOR
		float ior;
	#endif
	#ifdef USE_TRANSMISSION
		float transmission;
		float transmissionAlpha;
		float thickness;
		float attenuationDistance;
		vec3 attenuationColor;
	#endif
	#ifdef USE_ANISOTROPY
		float anisotropy;
		float alphaT;
		vec3 anisotropyT;
		vec3 anisotropyB;
	#endif
};
vec3 clearcoatSpecularDirect = vec3( 0.0 );
vec3 clearcoatSpecularIndirect = vec3( 0.0 );
vec3 sheenSpecularDirect = vec3( 0.0 );
vec3 sheenSpecularIndirect = vec3(0.0 );
vec3 Schlick_to_F0( const in vec3 f, const in float f90, const in float dotVH ) {
    float x = clamp( 1.0 - dotVH, 0.0, 1.0 );
    float x2 = x * x;
    float x5 = clamp( x * x2 * x2, 0.0, 0.9999 );
    return ( f - vec3( f90 ) * x5 ) / ( 1.0 - x5 );
}
float V_GGX_SmithCorrelated( const in float alpha, const in float dotNL, const in float dotNV ) {
	float a2 = pow2( alpha );
	float gv = dotNL * sqrt( a2 + ( 1.0 - a2 ) * pow2( dotNV ) );
	float gl = dotNV * sqrt( a2 + ( 1.0 - a2 ) * pow2( dotNL ) );
	return 0.5 / max( gv + gl, EPSILON );
}
float D_GGX( const in float alpha, const in float dotNH ) {
	float a2 = pow2( alpha );
	float denom = pow2( dotNH ) * ( a2 - 1.0 ) + 1.0;
	return RECIPROCAL_PI * a2 / pow2( denom );
}
#ifdef USE_ANISOTROPY
	float V_GGX_SmithCorrelated_Anisotropic( const in float alphaT, const in float alphaB, const in float dotTV, const in float dotBV, const in float dotTL, const in float dotBL, const in float dotNV, const in float dotNL ) {
		float gv = dotNL * length( vec3( alphaT * dotTV, alphaB * dotBV, dotNV ) );
		float gl = dotNV * length( vec3( alphaT * dotTL, alphaB * dotBL, dotNL ) );
		return 0.5 / max( gv + gl, EPSILON );
	}
	float D_GGX_Anisotropic( const in float alphaT, const in float alphaB, const in float dotNH, const in float dotTH, const in float dotBH ) {
		float a2 = alphaT * alphaB;
		highp vec3 v = vec3( alphaB * dotTH, alphaT * dotBH, a2 * dotNH );
		highp float v2 = dot( v, v );
		float w2 = a2 / v2;
		return RECIPROCAL_PI * a2 * pow2 ( w2 );
	}
#endif
#ifdef USE_CLEARCOAT
	vec3 BRDF_GGX_Clearcoat( const in vec3 lightDir, const in vec3 viewDir, const in vec3 normal, const in PhysicalMaterial material) {
		vec3 f0 = material.clearcoatF0;
		float f90 = material.clearcoatF90;
		float roughness = material.clearcoatRoughness;
		float alpha = pow2( roughness );
		vec3 halfDir = normalize( lightDir + viewDir );
		float dotNL = saturate( dot( normal, lightDir ) );
		float dotNV = saturate( dot( normal, viewDir ) );
		float dotNH = saturate( dot( normal, halfDir ) );
		float dotVH = saturate( dot( viewDir, halfDir ) );
		vec3 F = F_Schlick( f0, f90, dotVH );
		float V = V_GGX_SmithCorrelated( alpha, dotNL, dotNV );
		float D = D_GGX( alpha, dotNH );
		return F * ( V * D );
	}
#endif
vec3 BRDF_GGX( const in vec3 lightDir, const in vec3 viewDir, const in vec3 normal, const in PhysicalMaterial material ) {
	vec3 f0 = material.specularColorBlended;
	float f90 = material.specularF90;
	float roughness = material.roughness;
	float alpha = pow2( roughness );
	vec3 halfDir = normalize( lightDir + viewDir );
	float dotNL = saturate( dot( normal, lightDir ) );
	float dotNV = saturate( dot( normal, viewDir ) );
	float dotNH = saturate( dot( normal, halfDir ) );
	float dotVH = saturate( dot( viewDir, halfDir ) );
	vec3 F = F_Schlick( f0, f90, dotVH );
	#ifdef USE_IRIDESCENCE
		F = mix( F, material.iridescenceFresnel, material.iridescence );
	#endif
	#ifdef USE_ANISOTROPY
		float dotTL = dot( material.anisotropyT, lightDir );
		float dotTV = dot( material.anisotropyT, viewDir );
		float dotTH = dot( material.anisotropyT, halfDir );
		float dotBL = dot( material.anisotropyB, lightDir );
		float dotBV = dot( material.anisotropyB, viewDir );
		float dotBH = dot( material.anisotropyB, halfDir );
		float V = V_GGX_SmithCorrelated_Anisotropic( material.alphaT, alpha, dotTV, dotBV, dotTL, dotBL, dotNV, dotNL );
		float D = D_GGX_Anisotropic( material.alphaT, alpha, dotNH, dotTH, dotBH );
	#else
		float V = V_GGX_SmithCorrelated( alpha, dotNL, dotNV );
		float D = D_GGX( alpha, dotNH );
	#endif
	return F * ( V * D );
}
vec2 LTC_Uv( const in vec3 N, const in vec3 V, const in float roughness ) {
	const float LUT_SIZE = 64.0;
	const float LUT_SCALE = ( LUT_SIZE - 1.0 ) / LUT_SIZE;
	const float LUT_BIAS = 0.5 / LUT_SIZE;
	float dotNV = saturate( dot( N, V ) );
	vec2 uv = vec2( roughness, sqrt( 1.0 - dotNV ) );
	uv = uv * LUT_SCALE + LUT_BIAS;
	return uv;
}
float LTC_ClippedSphereFormFactor( const in vec3 f ) {
	float l = length( f );
	return max( ( l * l + f.z ) / ( l + 1.0 ), 0.0 );
}
vec3 LTC_EdgeVectorFormFactor( const in vec3 v1, const in vec3 v2 ) {
	float x = dot( v1, v2 );
	float y = abs( x );
	float a = 0.8543985 + ( 0.4965155 + 0.0145206 * y ) * y;
	float b = 3.4175940 + ( 4.1616724 + y ) * y;
	float v = a / b;
	float theta_sintheta = ( x > 0.0 ) ? v : 0.5 * inversesqrt( max( 1.0 - x * x, 1e-7 ) ) - v;
	return cross( v1, v2 ) * theta_sintheta;
}
vec3 LTC_Evaluate( const in vec3 N, const in vec3 V, const in vec3 P, const in mat3 mInv, const in vec3 rectCoords[ 4 ] ) {
	vec3 v1 = rectCoords[ 1 ] - rectCoords[ 0 ];
	vec3 v2 = rectCoords[ 3 ] - rectCoords[ 0 ];
	vec3 lightNormal = cross( v1, v2 );
	if( dot( lightNormal, P - rectCoords[ 0 ] ) < 0.0 ) return vec3( 0.0 );
	vec3 T1, T2;
	T1 = normalize( V - N * dot( V, N ) );
	T2 = - cross( N, T1 );
	mat3 mat = mInv * transpose( mat3( T1, T2, N ) );
	vec3 coords[ 4 ];
	coords[ 0 ] = mat * ( rectCoords[ 0 ] - P );
	coords[ 1 ] = mat * ( rectCoords[ 1 ] - P );
	coords[ 2 ] = mat * ( rectCoords[ 2 ] - P );
	coords[ 3 ] = mat * ( rectCoords[ 3 ] - P );
	coords[ 0 ] = normalize( coords[ 0 ] );
	coords[ 1 ] = normalize( coords[ 1 ] );
	coords[ 2 ] = normalize( coords[ 2 ] );
	coords[ 3 ] = normalize( coords[ 3 ] );
	vec3 vectorFormFactor = vec3( 0.0 );
	vectorFormFactor += LTC_EdgeVectorFormFactor( coords[ 0 ], coords[ 1 ] );
	vectorFormFactor += LTC_EdgeVectorFormFactor( coords[ 1 ], coords[ 2 ] );
	vectorFormFactor += LTC_EdgeVectorFormFactor( coords[ 2 ], coords[ 3 ] );
	vectorFormFactor += LTC_EdgeVectorFormFactor( coords[ 3 ], coords[ 0 ] );
	float result = LTC_ClippedSphereFormFactor( vectorFormFactor );
	return vec3( result );
}
#if defined( USE_SHEEN )
float D_Charlie( float roughness, float dotNH ) {
	float alpha = pow2( roughness );
	float invAlpha = 1.0 / alpha;
	float cos2h = dotNH * dotNH;
	float sin2h = max( 1.0 - cos2h, 0.0078125 );
	return ( 2.0 + invAlpha ) * pow( sin2h, invAlpha * 0.5 ) / ( 2.0 * PI );
}
float V_Neubelt( float dotNV, float dotNL ) {
	return saturate( 1.0 / ( 4.0 * ( dotNL + dotNV - dotNL * dotNV ) ) );
}
vec3 BRDF_Sheen( const in vec3 lightDir, const in vec3 viewDir, const in vec3 normal, vec3 sheenColor, const in float sheenRoughness ) {
	vec3 halfDir = normalize( lightDir + viewDir );
	float dotNL = saturate( dot( normal, lightDir ) );
	float dotNV = saturate( dot( normal, viewDir ) );
	float dotNH = saturate( dot( normal, halfDir ) );
	float D = D_Charlie( sheenRoughness, dotNH );
	float V = V_Neubelt( dotNV, dotNL );
	return sheenColor * ( D * V );
}
#endif
float IBLSheenBRDF( const in vec3 normal, const in vec3 viewDir, const in float roughness ) {
	float dotNV = saturate( dot( normal, viewDir ) );
	float r2 = roughness * roughness;
	float rInv = 1.0 / ( roughness + 0.1 );
	float a = -1.9362 + 1.0678 * roughness + 0.4573 * r2 - 0.8469 * rInv;
	float b = -0.6014 + 0.5538 * roughness - 0.4670 * r2 - 0.1255 * rInv;
	float DG = exp( a * dotNV + b );
	return saturate( DG );
}
vec3 EnvironmentBRDF( const in vec3 normal, const in vec3 viewDir, const in vec3 specularColor, const in float specularF90, const in float roughness ) {
	float dotNV = saturate( dot( normal, viewDir ) );
	vec2 fab = texture2D( dfgLUT, vec2( roughness, dotNV ) ).rg;
	return specularColor * fab.x + specularF90 * fab.y;
}
#ifdef USE_IRIDESCENCE
void computeMultiscatteringIridescence( const in vec3 normal, const in vec3 viewDir, const in vec3 specularColor, const in float specularF90, const in float iridescence, const in vec3 iridescenceF0, const in float roughness, inout vec3 singleScatter, inout vec3 multiScatter ) {
#else
void computeMultiscattering( const in vec3 normal, const in vec3 viewDir, const in vec3 specularColor, const in float specularF90, const in float roughness, inout vec3 singleScatter, inout vec3 multiScatter ) {
#endif
	float dotNV = saturate( dot( normal, viewDir ) );
	vec2 fab = texture2D( dfgLUT, vec2( roughness, dotNV ) ).rg;
	#ifdef USE_IRIDESCENCE
		vec3 Fr = mix( specularColor, iridescenceF0, iridescence );
	#else
		vec3 Fr = specularColor;
	#endif
	vec3 FssEss = Fr * fab.x + specularF90 * fab.y;
	float Ess = fab.x + fab.y;
	float Ems = 1.0 - Ess;
	vec3 Favg = Fr + ( 1.0 - Fr ) * 0.047619;	vec3 Fms = FssEss * Favg / ( 1.0 - Ems * Favg );
	singleScatter += FssEss;
	multiScatter += Fms * Ems;
}
vec3 BRDF_GGX_Multiscatter( const in vec3 lightDir, const in vec3 viewDir, const in vec3 normal, const in PhysicalMaterial material ) {
	vec3 singleScatter = BRDF_GGX( lightDir, viewDir, normal, material );
	float dotNL = saturate( dot( normal, lightDir ) );
	float dotNV = saturate( dot( normal, viewDir ) );
	vec2 dfgV = texture2D( dfgLUT, vec2( material.roughness, dotNV ) ).rg;
	vec2 dfgL = texture2D( dfgLUT, vec2( material.roughness, dotNL ) ).rg;
	vec3 FssEss_V = material.specularColorBlended * dfgV.x + material.specularF90 * dfgV.y;
	vec3 FssEss_L = material.specularColorBlended * dfgL.x + material.specularF90 * dfgL.y;
	float Ess_V = dfgV.x + dfgV.y;
	float Ess_L = dfgL.x + dfgL.y;
	float Ems_V = 1.0 - Ess_V;
	float Ems_L = 1.0 - Ess_L;
	vec3 Favg = material.specularColorBlended + ( 1.0 - material.specularColorBlended ) * 0.047619;
	vec3 Fms = FssEss_V * FssEss_L * Favg / ( 1.0 - Ems_V * Ems_L * Favg + EPSILON );
	float compensationFactor = Ems_V * Ems_L;
	vec3 multiScatter = Fms * compensationFactor;
	return singleScatter + multiScatter;
}
#if NUM_RECT_AREA_LIGHTS > 0
	void RE_Direct_RectArea_Physical( const in RectAreaLight rectAreaLight, const in vec3 geometryPosition, const in vec3 geometryNormal, const in vec3 geometryViewDir, const in vec3 geometryClearcoatNormal, const in PhysicalMaterial material, inout ReflectedLight reflectedLight ) {
		vec3 normal = geometryNormal;
		vec3 viewDir = geometryViewDir;
		vec3 position = geometryPosition;
		vec3 lightPos = rectAreaLight.position;
		vec3 halfWidth = rectAreaLight.halfWidth;
		vec3 halfHeight = rectAreaLight.halfHeight;
		vec3 lightColor = rectAreaLight.color;
		float roughness = material.roughness;
		vec3 rectCoords[ 4 ];
		rectCoords[ 0 ] = lightPos + halfWidth - halfHeight;		rectCoords[ 1 ] = lightPos - halfWidth - halfHeight;
		rectCoords[ 2 ] = lightPos - halfWidth + halfHeight;
		rectCoords[ 3 ] = lightPos + halfWidth + halfHeight;
		vec2 uv = LTC_Uv( normal, viewDir, roughness );
		vec4 t1 = texture2D( ltc_1, uv );
		vec4 t2 = texture2D( ltc_2, uv );
		mat3 mInv = mat3(
			vec3( t1.x, 0, t1.y ),
			vec3(    0, 1,    0 ),
			vec3( t1.z, 0, t1.w )
		);
		vec3 fresnel = ( material.specularColorBlended * t2.x + ( material.specularF90 - material.specularColorBlended ) * t2.y );
		reflectedLight.directSpecular += lightColor * fresnel * LTC_Evaluate( normal, viewDir, position, mInv, rectCoords );
		reflectedLight.directDiffuse += lightColor * material.diffuseContribution * LTC_Evaluate( normal, viewDir, position, mat3( 1.0 ), rectCoords );
		#ifdef USE_CLEARCOAT
			vec3 Ncc = geometryClearcoatNormal;
			vec2 uvClearcoat = LTC_Uv( Ncc, viewDir, material.clearcoatRoughness );
			vec4 t1Clearcoat = texture2D( ltc_1, uvClearcoat );
			vec4 t2Clearcoat = texture2D( ltc_2, uvClearcoat );
			mat3 mInvClearcoat = mat3(
				vec3( t1Clearcoat.x, 0, t1Clearcoat.y ),
				vec3(             0, 1,             0 ),
				vec3( t1Clearcoat.z, 0, t1Clearcoat.w )
			);
			vec3 fresnelClearcoat = material.clearcoatF0 * t2Clearcoat.x + ( material.clearcoatF90 - material.clearcoatF0 ) * t2Clearcoat.y;
			clearcoatSpecularDirect += lightColor * fresnelClearcoat * LTC_Evaluate( Ncc, viewDir, position, mInvClearcoat, rectCoords );
		#endif
	}
#endif
void RE_Direct_Physical( const in IncidentLight directLight, const in vec3 geometryPosition, const in vec3 geometryNormal, const in vec3 geometryViewDir, const in vec3 geometryClearcoatNormal, const in PhysicalMaterial material, inout ReflectedLight reflectedLight ) {
	float dotNL = saturate( dot( geometryNormal, directLight.direction ) );
	vec3 irradiance = dotNL * directLight.color;
	#ifdef USE_CLEARCOAT
		float dotNLcc = saturate( dot( geometryClearcoatNormal, directLight.direction ) );
		vec3 ccIrradiance = dotNLcc * directLight.color;
		clearcoatSpecularDirect += ccIrradiance * BRDF_GGX_Clearcoat( directLight.direction, geometryViewDir, geometryClearcoatNormal, material );
	#endif
	#ifdef USE_SHEEN
 
 		sheenSpecularDirect += irradiance * BRDF_Sheen( directLight.direction, geometryViewDir, geometryNormal, material.sheenColor, material.sheenRoughness );
 
 		float sheenAlbedoV = IBLSheenBRDF( geometryNormal, geometryViewDir, material.sheenRoughness );
 		float sheenAlbedoL = IBLSheenBRDF( geometryNormal, directLight.direction, material.sheenRoughness );
 
 		float sheenEnergyComp = 1.0 - max3( material.sheenColor ) * max( sheenAlbedoV, sheenAlbedoL );
 
 		irradiance *= sheenEnergyComp;
 
 	#endif
	reflectedLight.directSpecular += irradiance * BRDF_GGX_Multiscatter( directLight.direction, geometryViewDir, geometryNormal, material );
	reflectedLight.directDiffuse += irradiance * BRDF_Lambert( material.diffuseContribution );
}
void RE_IndirectDiffuse_Physical( const in vec3 irradiance, const in vec3 geometryPosition, const in vec3 geometryNormal, const in vec3 geometryViewDir, const in vec3 geometryClearcoatNormal, const in PhysicalMaterial material, inout ReflectedLight reflectedLight ) {
	vec3 diffuse = irradiance * BRDF_Lambert( material.diffuseContribution );
	#ifdef USE_SHEEN
		float sheenAlbedo = IBLSheenBRDF( geometryNormal, geometryViewDir, material.sheenRoughness );
		float sheenEnergyComp = 1.0 - max3( material.sheenColor ) * sheenAlbedo;
		diffuse *= sheenEnergyComp;
	#endif
	reflectedLight.indirectDiffuse += diffuse;
}
void RE_IndirectSpecular_Physical( const in vec3 radiance, const in vec3 irradiance, const in vec3 clearcoatRadiance, const in vec3 geometryPosition, const in vec3 geometryNormal, const in vec3 geometryViewDir, const in vec3 geometryClearcoatNormal, const in PhysicalMaterial material, inout ReflectedLight reflectedLight) {
	#ifdef USE_CLEARCOAT
		clearcoatSpecularIndirect += clearcoatRadiance * EnvironmentBRDF( geometryClearcoatNormal, geometryViewDir, material.clearcoatF0, material.clearcoatF90, material.clearcoatRoughness );
	#endif
	#ifdef USE_SHEEN
		sheenSpecularIndirect += irradiance * material.sheenColor * IBLSheenBRDF( geometryNormal, geometryViewDir, material.sheenRoughness ) * RECIPROCAL_PI;
 	#endif
	vec3 singleScatteringDielectric = vec3( 0.0 );
	vec3 multiScatteringDielectric = vec3( 0.0 );
	vec3 singleScatteringMetallic = vec3( 0.0 );
	vec3 multiScatteringMetallic = vec3( 0.0 );
	#ifdef USE_IRIDESCENCE
		computeMultiscatteringIridescence( geometryNormal, geometryViewDir, material.specularColor, material.specularF90, material.iridescence, material.iridescenceFresnelDielectric, material.roughness, singleScatteringDielectric, multiScatteringDielectric );
		computeMultiscatteringIridescence( geometryNormal, geometryViewDir, material.diffuseColor, material.specularF90, material.iridescence, material.iridescenceFresnelMetallic, material.roughness, singleScatteringMetallic, multiScatteringMetallic );
	#else
		computeMultiscattering( geometryNormal, geometryViewDir, material.specularColor, material.specularF90, material.roughness, singleScatteringDielectric, multiScatteringDielectric );
		computeMultiscattering( geometryNormal, geometryViewDir, material.diffuseColor, material.specularF90, material.roughness, singleScatteringMetallic, multiScatteringMetallic );
	#endif
	vec3 singleScattering = mix( singleScatteringDielectric, singleScatteringMetallic, material.metalness );
	vec3 multiScattering = mix( multiScatteringDielectric, multiScatteringMetallic, material.metalness );
	vec3 totalScatteringDielectric = singleScatteringDielectric + multiScatteringDielectric;
	vec3 diffuse = material.diffuseContribution * ( 1.0 - totalScatteringDielectric );
	vec3 cosineWeightedIrradiance = irradiance * RECIPROCAL_PI;
	vec3 indirectSpecular = radiance * singleScattering;
	indirectSpecular += multiScattering * cosineWeightedIrradiance;
	vec3 indirectDiffuse = diffuse * cosineWeightedIrradiance;
	#ifdef USE_SHEEN
		float sheenAlbedo = IBLSheenBRDF( geometryNormal, geometryViewDir, material.sheenRoughness );
		float sheenEnergyComp = 1.0 - max3( material.sheenColor ) * sheenAlbedo;
		indirectSpecular *= sheenEnergyComp;
		indirectDiffuse *= sheenEnergyComp;
	#endif
	reflectedLight.indirectSpecular += indirectSpecular;
	reflectedLight.indirectDiffuse += indirectDiffuse;
}
#define RE_Direct				RE_Direct_Physical
#define RE_Direct_RectArea		RE_Direct_RectArea_Physical
#define RE_IndirectDiffuse		RE_IndirectDiffuse_Physical
#define RE_IndirectSpecular		RE_IndirectSpecular_Physical
float computeSpecularOcclusion( const in float dotNV, const in float ambientOcclusion, const in float roughness ) {
	return saturate( pow( dotNV + ambientOcclusion, exp2( - 16.0 * roughness - 1.0 ) ) - 1.0 + ambientOcclusion );
}`,TM=`
vec3 geometryPosition = - vViewPosition;
vec3 geometryNormal = normal;
vec3 geometryViewDir = ( isOrthographic ) ? vec3( 0, 0, 1 ) : normalize( vViewPosition );
vec3 geometryClearcoatNormal = vec3( 0.0 );
#ifdef USE_CLEARCOAT
	geometryClearcoatNormal = clearcoatNormal;
#endif
#ifdef USE_IRIDESCENCE
	float dotNVi = saturate( dot( normal, geometryViewDir ) );
	if ( material.iridescenceThickness == 0.0 ) {
		material.iridescence = 0.0;
	} else {
		material.iridescence = saturate( material.iridescence );
	}
	if ( material.iridescence > 0.0 ) {
		material.iridescenceFresnelDielectric = evalIridescence( 1.0, material.iridescenceIOR, dotNVi, material.iridescenceThickness, material.specularColor );
		material.iridescenceFresnelMetallic = evalIridescence( 1.0, material.iridescenceIOR, dotNVi, material.iridescenceThickness, material.diffuseColor );
		material.iridescenceFresnel = mix( material.iridescenceFresnelDielectric, material.iridescenceFresnelMetallic, material.metalness );
		material.iridescenceF0 = Schlick_to_F0( material.iridescenceFresnel, 1.0, dotNVi );
	}
#endif
IncidentLight directLight;
#if ( NUM_POINT_LIGHTS > 0 ) && defined( RE_Direct )
	PointLight pointLight;
	#if defined( USE_SHADOWMAP ) && NUM_POINT_LIGHT_SHADOWS > 0
	PointLightShadow pointLightShadow;
	#endif
	#pragma unroll_loop_start
	for ( int i = 0; i < NUM_POINT_LIGHTS; i ++ ) {
		pointLight = pointLights[ i ];
		getPointLightInfo( pointLight, geometryPosition, directLight );
		#if defined( USE_SHADOWMAP ) && ( UNROLLED_LOOP_INDEX < NUM_POINT_LIGHT_SHADOWS ) && ( defined( SHADOWMAP_TYPE_PCF ) || defined( SHADOWMAP_TYPE_BASIC ) )
		pointLightShadow = pointLightShadows[ i ];
		directLight.color *= ( directLight.visible && receiveShadow ) ? getPointShadow( pointShadowMap[ i ], pointLightShadow.shadowMapSize, pointLightShadow.shadowIntensity, pointLightShadow.shadowBias, pointLightShadow.shadowRadius, vPointShadowCoord[ i ], pointLightShadow.shadowCameraNear, pointLightShadow.shadowCameraFar ) : 1.0;
		#endif
		RE_Direct( directLight, geometryPosition, geometryNormal, geometryViewDir, geometryClearcoatNormal, material, reflectedLight );
	}
	#pragma unroll_loop_end
#endif
#if ( NUM_SPOT_LIGHTS > 0 ) && defined( RE_Direct )
	SpotLight spotLight;
	vec4 spotColor;
	vec3 spotLightCoord;
	bool inSpotLightMap;
	#if defined( USE_SHADOWMAP ) && NUM_SPOT_LIGHT_SHADOWS > 0
	SpotLightShadow spotLightShadow;
	#endif
	#pragma unroll_loop_start
	for ( int i = 0; i < NUM_SPOT_LIGHTS; i ++ ) {
		spotLight = spotLights[ i ];
		getSpotLightInfo( spotLight, geometryPosition, directLight );
		#if ( UNROLLED_LOOP_INDEX < NUM_SPOT_LIGHT_SHADOWS_WITH_MAPS )
		#define SPOT_LIGHT_MAP_INDEX UNROLLED_LOOP_INDEX
		#elif ( UNROLLED_LOOP_INDEX < NUM_SPOT_LIGHT_SHADOWS )
		#define SPOT_LIGHT_MAP_INDEX NUM_SPOT_LIGHT_MAPS
		#else
		#define SPOT_LIGHT_MAP_INDEX ( UNROLLED_LOOP_INDEX - NUM_SPOT_LIGHT_SHADOWS + NUM_SPOT_LIGHT_SHADOWS_WITH_MAPS )
		#endif
		#if ( SPOT_LIGHT_MAP_INDEX < NUM_SPOT_LIGHT_MAPS )
			spotLightCoord = vSpotLightCoord[ i ].xyz / vSpotLightCoord[ i ].w;
			inSpotLightMap = all( lessThan( abs( spotLightCoord * 2. - 1. ), vec3( 1.0 ) ) );
			spotColor = texture2D( spotLightMap[ SPOT_LIGHT_MAP_INDEX ], spotLightCoord.xy );
			directLight.color = inSpotLightMap ? directLight.color * spotColor.rgb : directLight.color;
		#endif
		#undef SPOT_LIGHT_MAP_INDEX
		#if defined( USE_SHADOWMAP ) && ( UNROLLED_LOOP_INDEX < NUM_SPOT_LIGHT_SHADOWS )
		spotLightShadow = spotLightShadows[ i ];
		directLight.color *= ( directLight.visible && receiveShadow ) ? getShadow( spotShadowMap[ i ], spotLightShadow.shadowMapSize, spotLightShadow.shadowIntensity, spotLightShadow.shadowBias, spotLightShadow.shadowRadius, vSpotLightCoord[ i ] ) : 1.0;
		#endif
		RE_Direct( directLight, geometryPosition, geometryNormal, geometryViewDir, geometryClearcoatNormal, material, reflectedLight );
	}
	#pragma unroll_loop_end
#endif
#if ( NUM_DIR_LIGHTS > 0 ) && defined( RE_Direct )
	DirectionalLight directionalLight;
	#if defined( USE_SHADOWMAP ) && NUM_DIR_LIGHT_SHADOWS > 0
	DirectionalLightShadow directionalLightShadow;
	#endif
	#pragma unroll_loop_start
	for ( int i = 0; i < NUM_DIR_LIGHTS; i ++ ) {
		directionalLight = directionalLights[ i ];
		getDirectionalLightInfo( directionalLight, directLight );
		#if defined( USE_SHADOWMAP ) && ( UNROLLED_LOOP_INDEX < NUM_DIR_LIGHT_SHADOWS )
		directionalLightShadow = directionalLightShadows[ i ];
		directLight.color *= ( directLight.visible && receiveShadow ) ? getShadow( directionalShadowMap[ i ], directionalLightShadow.shadowMapSize, directionalLightShadow.shadowIntensity, directionalLightShadow.shadowBias, directionalLightShadow.shadowRadius, vDirectionalShadowCoord[ i ] ) : 1.0;
		#endif
		RE_Direct( directLight, geometryPosition, geometryNormal, geometryViewDir, geometryClearcoatNormal, material, reflectedLight );
	}
	#pragma unroll_loop_end
#endif
#if ( NUM_RECT_AREA_LIGHTS > 0 ) && defined( RE_Direct_RectArea )
	RectAreaLight rectAreaLight;
	#pragma unroll_loop_start
	for ( int i = 0; i < NUM_RECT_AREA_LIGHTS; i ++ ) {
		rectAreaLight = rectAreaLights[ i ];
		RE_Direct_RectArea( rectAreaLight, geometryPosition, geometryNormal, geometryViewDir, geometryClearcoatNormal, material, reflectedLight );
	}
	#pragma unroll_loop_end
#endif
#if defined( RE_IndirectDiffuse )
	vec3 iblIrradiance = vec3( 0.0 );
	vec3 irradiance = getAmbientLightIrradiance( ambientLightColor );
	#if defined( USE_LIGHT_PROBES )
		irradiance += getLightProbeIrradiance( lightProbe, geometryNormal );
	#endif
	#if ( NUM_HEMI_LIGHTS > 0 )
		#pragma unroll_loop_start
		for ( int i = 0; i < NUM_HEMI_LIGHTS; i ++ ) {
			irradiance += getHemisphereLightIrradiance( hemisphereLights[ i ], geometryNormal );
		}
		#pragma unroll_loop_end
	#endif
	#ifdef USE_LIGHT_PROBES_GRID
		vec3 probeWorldPos = ( ( vec4( geometryPosition, 1.0 ) - viewMatrix[ 3 ] ) * viewMatrix ).xyz;
		vec3 probeWorldNormal = transformNormalByInverseViewMatrix( geometryNormal, viewMatrix );
		irradiance += getLightProbeGridIrradiance( probeWorldPos, probeWorldNormal );
	#endif
#endif
#if defined( RE_IndirectSpecular )
	vec3 radiance = vec3( 0.0 );
	vec3 clearcoatRadiance = vec3( 0.0 );
#endif`,wM=`#if defined( RE_IndirectDiffuse )
	#ifdef USE_LIGHTMAP
		vec4 lightMapTexel = texture2D( lightMap, vLightMapUv );
		vec3 lightMapIrradiance = lightMapTexel.rgb * lightMapIntensity;
		irradiance += lightMapIrradiance;
	#endif
	#if defined( USE_ENVMAP ) && defined( ENVMAP_TYPE_CUBE_UV )
		#if defined( STANDARD ) || defined( LAMBERT ) || defined( PHONG )
			iblIrradiance += getIBLIrradiance( geometryNormal );
		#endif
	#endif
#endif
#if defined( USE_ENVMAP ) && defined( RE_IndirectSpecular )
	#ifdef USE_ANISOTROPY
		radiance += getIBLAnisotropyRadiance( geometryViewDir, geometryNormal, material.roughness, material.anisotropyB, material.anisotropy );
	#else
		radiance += getIBLRadiance( geometryViewDir, geometryNormal, material.roughness );
	#endif
	#ifdef USE_CLEARCOAT
		clearcoatRadiance += getIBLRadiance( geometryViewDir, geometryClearcoatNormal, material.clearcoatRoughness );
	#endif
#endif`,AM=`#if defined( RE_IndirectDiffuse )
	#if defined( LAMBERT ) || defined( PHONG )
		irradiance += iblIrradiance;
	#endif
	RE_IndirectDiffuse( irradiance, geometryPosition, geometryNormal, geometryViewDir, geometryClearcoatNormal, material, reflectedLight );
#endif
#if defined( RE_IndirectSpecular )
	RE_IndirectSpecular( radiance, iblIrradiance, clearcoatRadiance, geometryPosition, geometryNormal, geometryViewDir, geometryClearcoatNormal, material, reflectedLight );
#endif`,RM=`#ifdef USE_LIGHT_PROBES_GRID
uniform highp sampler3D probesSH;
uniform vec3 probesMin;
uniform vec3 probesMax;
uniform vec3 probesResolution;
vec3 getLightProbeGridIrradiance( vec3 worldPos, vec3 worldNormal ) {
	vec3 res = probesResolution;
	vec3 gridRange = probesMax - probesMin;
	vec3 resMinusOne = res - 1.0;
	vec3 probeSpacing = gridRange / resMinusOne;
	vec3 samplePos = worldPos + worldNormal * probeSpacing * 0.5;
	vec3 uvw = clamp( ( samplePos - probesMin ) / gridRange, 0.0, 1.0 );
	uvw = uvw * resMinusOne / res + 0.5 / res;
	float nz          = res.z;
	float paddedSlices = nz + 2.0;
	float atlasDepth  = 7.0 * paddedSlices;
	float uvZBase     = uvw.z * nz + 1.0;
	vec4 s0 = texture( probesSH, vec3( uvw.xy, ( uvZBase                       ) / atlasDepth ) );
	vec4 s1 = texture( probesSH, vec3( uvw.xy, ( uvZBase +       paddedSlices   ) / atlasDepth ) );
	vec4 s2 = texture( probesSH, vec3( uvw.xy, ( uvZBase + 2.0 * paddedSlices   ) / atlasDepth ) );
	vec4 s3 = texture( probesSH, vec3( uvw.xy, ( uvZBase + 3.0 * paddedSlices   ) / atlasDepth ) );
	vec4 s4 = texture( probesSH, vec3( uvw.xy, ( uvZBase + 4.0 * paddedSlices   ) / atlasDepth ) );
	vec4 s5 = texture( probesSH, vec3( uvw.xy, ( uvZBase + 5.0 * paddedSlices   ) / atlasDepth ) );
	vec4 s6 = texture( probesSH, vec3( uvw.xy, ( uvZBase + 6.0 * paddedSlices   ) / atlasDepth ) );
	vec3 c0 = s0.xyz;
	vec3 c1 = vec3( s0.w, s1.xy );
	vec3 c2 = vec3( s1.zw, s2.x );
	vec3 c3 = s2.yzw;
	vec3 c4 = s3.xyz;
	vec3 c5 = vec3( s3.w, s4.xy );
	vec3 c6 = vec3( s4.zw, s5.x );
	vec3 c7 = s5.yzw;
	vec3 c8 = s6.xyz;
	float x = worldNormal.x, y = worldNormal.y, z = worldNormal.z;
	vec3 result = c0 * 0.886227;
	result += c1 * 2.0 * 0.511664 * y;
	result += c2 * 2.0 * 0.511664 * z;
	result += c3 * 2.0 * 0.511664 * x;
	result += c4 * 2.0 * 0.429043 * x * y;
	result += c5 * 2.0 * 0.429043 * y * z;
	result += c6 * ( 0.743125 * z * z - 0.247708 );
	result += c7 * 2.0 * 0.429043 * x * z;
	result += c8 * 0.429043 * ( x * x - y * y );
	return max( result, vec3( 0.0 ) );
}
#endif`,CM=`#if defined( USE_LOGARITHMIC_DEPTH_BUFFER )
	gl_FragDepth = vIsPerspective == 0.0 ? gl_FragCoord.z : log2( vFragDepth ) * logDepthBufFC * 0.5;
#endif`,PM=`#if defined( USE_LOGARITHMIC_DEPTH_BUFFER )
	uniform float logDepthBufFC;
	varying float vFragDepth;
	varying float vIsPerspective;
#endif`,LM=`#ifdef USE_LOGARITHMIC_DEPTH_BUFFER
	varying float vFragDepth;
	varying float vIsPerspective;
#endif`,IM=`#ifdef USE_LOGARITHMIC_DEPTH_BUFFER
	vFragDepth = 1.0 + gl_Position.w;
	vIsPerspective = float( isPerspectiveMatrix( projectionMatrix ) );
#endif`,DM=`#ifdef USE_MAP
	vec4 sampledDiffuseColor = texture2D( map, vMapUv );
	#ifdef DECODE_VIDEO_TEXTURE
		sampledDiffuseColor = sRGBTransferEOTF( sampledDiffuseColor );
	#endif
	diffuseColor *= sampledDiffuseColor;
#endif`,BM=`#ifdef USE_MAP
	uniform sampler2D map;
#endif`,FM=`#if defined( USE_MAP ) || defined( USE_ALPHAMAP )
	#if defined( USE_POINTS_UV )
		vec2 uv = vUv;
	#else
		vec2 uv = ( uvTransform * vec3( gl_PointCoord.x, 1.0 - gl_PointCoord.y, 1 ) ).xy;
	#endif
#endif
#ifdef USE_MAP
	diffuseColor *= texture2D( map, uv );
#endif
#ifdef USE_ALPHAMAP
	diffuseColor.a *= texture2D( alphaMap, uv ).g;
#endif`,NM=`#if defined( USE_POINTS_UV )
	varying vec2 vUv;
#else
	#if defined( USE_MAP ) || defined( USE_ALPHAMAP )
		uniform mat3 uvTransform;
	#endif
#endif
#ifdef USE_MAP
	uniform sampler2D map;
#endif
#ifdef USE_ALPHAMAP
	uniform sampler2D alphaMap;
#endif`,OM=`float metalnessFactor = metalness;
#ifdef USE_METALNESSMAP
	vec4 texelMetalness = texture2D( metalnessMap, vMetalnessMapUv );
	metalnessFactor *= texelMetalness.b;
#endif`,UM=`#ifdef USE_METALNESSMAP
	uniform sampler2D metalnessMap;
#endif`,HM=`#ifdef USE_INSTANCING_MORPH
	float morphTargetInfluences[ MORPHTARGETS_COUNT ];
	float morphTargetBaseInfluence = texelFetch( morphTexture, ivec2( 0, gl_InstanceID ), 0 ).r;
	for ( int i = 0; i < MORPHTARGETS_COUNT; i ++ ) {
		morphTargetInfluences[i] =  texelFetch( morphTexture, ivec2( i + 1, gl_InstanceID ), 0 ).r;
	}
#endif`,zM=`#if defined( USE_MORPHCOLORS )
	vColor *= morphTargetBaseInfluence;
	for ( int i = 0; i < MORPHTARGETS_COUNT; i ++ ) {
		#if defined( USE_COLOR_ALPHA )
			if ( morphTargetInfluences[ i ] != 0.0 ) vColor += getMorph( gl_VertexID, i, 2 ) * morphTargetInfluences[ i ];
		#elif defined( USE_COLOR )
			if ( morphTargetInfluences[ i ] != 0.0 ) vColor += getMorph( gl_VertexID, i, 2 ).rgb * morphTargetInfluences[ i ];
		#endif
	}
#endif`,kM=`#ifdef USE_MORPHNORMALS
	objectNormal *= morphTargetBaseInfluence;
	for ( int i = 0; i < MORPHTARGETS_COUNT; i ++ ) {
		if ( morphTargetInfluences[ i ] != 0.0 ) objectNormal += getMorph( gl_VertexID, i, 1 ).xyz * morphTargetInfluences[ i ];
	}
#endif`,GM=`#ifdef USE_MORPHTARGETS
	#ifndef USE_INSTANCING_MORPH
		uniform float morphTargetBaseInfluence;
		uniform float morphTargetInfluences[ MORPHTARGETS_COUNT ];
	#endif
	uniform sampler2DArray morphTargetsTexture;
	uniform ivec2 morphTargetsTextureSize;
	vec4 getMorph( const in int vertexIndex, const in int morphTargetIndex, const in int offset ) {
		int texelIndex = vertexIndex * MORPHTARGETS_TEXTURE_STRIDE + offset;
		int y = texelIndex / morphTargetsTextureSize.x;
		int x = texelIndex - y * morphTargetsTextureSize.x;
		ivec3 morphUV = ivec3( x, y, morphTargetIndex );
		return texelFetch( morphTargetsTexture, morphUV, 0 );
	}
#endif`,VM=`#ifdef USE_MORPHTARGETS
	transformed *= morphTargetBaseInfluence;
	for ( int i = 0; i < MORPHTARGETS_COUNT; i ++ ) {
		if ( morphTargetInfluences[ i ] != 0.0 ) transformed += getMorph( gl_VertexID, i, 0 ).xyz * morphTargetInfluences[ i ];
	}
#endif`,WM=`float faceDirection = gl_FrontFacing ? 1.0 : - 1.0;
#ifdef FLAT_SHADED
	vec3 fdx = dFdx( vViewPosition );
	vec3 fdy = dFdy( vViewPosition );
	vec3 normal = normalize( cross( fdx, fdy ) );
#else
	vec3 normal = normalize( vNormal );
	#ifdef DOUBLE_SIDED
		normal *= faceDirection;
	#endif
#endif
#if defined( USE_NORMALMAP_TANGENTSPACE ) || defined( USE_CLEARCOAT_NORMALMAP ) || defined( USE_ANISOTROPY )
	#ifdef USE_TANGENT
		mat3 tbn = mat3( normalize( vTangent ), normalize( vBitangent ), normal );
	#else
		mat3 tbn = getTangentFrame( - vViewPosition, normal,
		#if defined( USE_NORMALMAP )
			vNormalMapUv
		#elif defined( USE_CLEARCOAT_NORMALMAP )
			vClearcoatNormalMapUv
		#else
			vUv
		#endif
		);
	#endif
	#ifdef DOUBLE_SIDED
		tbn[0] *= faceDirection;
		tbn[1] *= faceDirection;
	#endif
#endif
#ifdef USE_CLEARCOAT_NORMALMAP
	#ifdef USE_TANGENT
		mat3 tbn2 = mat3( normalize( vTangent ), normalize( vBitangent ), normal );
	#else
		mat3 tbn2 = getTangentFrame( - vViewPosition, normal, vClearcoatNormalMapUv );
	#endif
	#ifdef DOUBLE_SIDED
		tbn2[0] *= faceDirection;
		tbn2[1] *= faceDirection;
	#endif
#endif
vec3 nonPerturbedNormal = normal;`,XM=`#ifdef USE_NORMALMAP_OBJECTSPACE
	normal = texture2D( normalMap, vNormalMapUv ).xyz * 2.0 - 1.0;
	#ifdef FLIP_SIDED
		normal = - normal;
	#endif
	#ifdef DOUBLE_SIDED
		normal = normal * faceDirection;
	#endif
	normal = normalize( normalMatrix * normal );
#elif defined( USE_NORMALMAP_TANGENTSPACE )
	vec3 mapN = texture2D( normalMap, vNormalMapUv ).xyz * 2.0 - 1.0;
	#if defined( USE_PACKED_NORMALMAP )
		mapN = vec3( mapN.xy, sqrt( saturate( 1.0 - dot( mapN.xy, mapN.xy ) ) ) );
	#endif
	mapN.xy *= normalScale;
	normal = normalize( tbn * mapN );
#elif defined( USE_BUMPMAP )
	normal = perturbNormalArb( - vViewPosition, normal, dHdxy_fwd(), faceDirection );
#endif`,YM=`#ifndef FLAT_SHADED
	varying vec3 vNormal;
	#ifdef USE_TANGENT
		varying vec3 vTangent;
		varying vec3 vBitangent;
	#endif
#endif`,KM=`#ifndef FLAT_SHADED
	varying vec3 vNormal;
	#ifdef USE_TANGENT
		varying vec3 vTangent;
		varying vec3 vBitangent;
	#endif
#endif`,qM=`#ifndef FLAT_SHADED
	vNormal = normalize( transformedNormal );
	#ifdef USE_TANGENT
		vTangent = normalize( transformedTangent );
		vBitangent = normalize( cross( vNormal, vTangent ) * tangent.w );
		#ifdef FLIP_SIDED
			vBitangent = - vBitangent;
		#endif
	#endif
#endif`,ZM=`#ifdef USE_NORMALMAP
	uniform sampler2D normalMap;
	uniform vec2 normalScale;
#endif
#ifdef USE_NORMALMAP_OBJECTSPACE
	uniform mat3 normalMatrix;
#endif
#if ! defined ( USE_TANGENT ) && ( defined ( USE_NORMALMAP_TANGENTSPACE ) || defined ( USE_CLEARCOAT_NORMALMAP ) || defined( USE_ANISOTROPY ) )
	mat3 getTangentFrame( vec3 eye_pos, vec3 surf_norm, vec2 uv ) {
		vec3 q0 = dFdx( eye_pos.xyz );
		vec3 q1 = dFdy( eye_pos.xyz );
		vec2 st0 = dFdx( uv.st );
		vec2 st1 = dFdy( uv.st );
		vec3 N = surf_norm;
		vec3 q1perp = cross( q1, N );
		vec3 q0perp = cross( N, q0 );
		vec3 T = q1perp * st0.x + q0perp * st1.x;
		vec3 B = q1perp * st0.y + q0perp * st1.y;
		float det = max( dot( T, T ), dot( B, B ) );
		float scale = ( det == 0.0 ) ? 0.0 : inversesqrt( det );
		return mat3( T * scale, B * scale, N );
	}
#endif`,jM=`#ifdef USE_CLEARCOAT
	vec3 clearcoatNormal = nonPerturbedNormal;
#endif`,JM=`#ifdef USE_CLEARCOAT_NORMALMAP
	vec3 clearcoatMapN = texture2D( clearcoatNormalMap, vClearcoatNormalMapUv ).xyz * 2.0 - 1.0;
	clearcoatMapN.xy *= clearcoatNormalScale;
	clearcoatNormal = normalize( tbn2 * clearcoatMapN );
#endif`,QM=`#ifdef USE_CLEARCOATMAP
	uniform sampler2D clearcoatMap;
#endif
#ifdef USE_CLEARCOAT_NORMALMAP
	uniform sampler2D clearcoatNormalMap;
	uniform vec2 clearcoatNormalScale;
#endif
#ifdef USE_CLEARCOAT_ROUGHNESSMAP
	uniform sampler2D clearcoatRoughnessMap;
#endif`,$M=`#ifdef USE_IRIDESCENCEMAP
	uniform sampler2D iridescenceMap;
#endif
#ifdef USE_IRIDESCENCE_THICKNESSMAP
	uniform sampler2D iridescenceThicknessMap;
#endif`,eS=`#ifdef OPAQUE
diffuseColor.a = 1.0;
#endif
#ifdef USE_TRANSMISSION
diffuseColor.a *= material.transmissionAlpha;
#endif
gl_FragColor = vec4( outgoingLight, diffuseColor.a );`,tS=`vec3 packNormalToRGB( const in vec3 normal ) {
	return normalize( normal ) * 0.5 + 0.5;
}
vec3 unpackRGBToNormal( const in vec3 rgb ) {
	return 2.0 * rgb.xyz - 1.0;
}
const float PackUpscale = 256. / 255.;const float UnpackDownscale = 255. / 256.;const float ShiftRight8 = 1. / 256.;
const float Inv255 = 1. / 255.;
const vec4 PackFactors = vec4( 1.0, 256.0, 256.0 * 256.0, 256.0 * 256.0 * 256.0 );
const vec2 UnpackFactors2 = vec2( UnpackDownscale, 1.0 / PackFactors.g );
const vec3 UnpackFactors3 = vec3( UnpackDownscale / PackFactors.rg, 1.0 / PackFactors.b );
const vec4 UnpackFactors4 = vec4( UnpackDownscale / PackFactors.rgb, 1.0 / PackFactors.a );
vec4 packDepthToRGBA( const in float v ) {
	if( v <= 0.0 )
		return vec4( 0., 0., 0., 0. );
	if( v >= 1.0 )
		return vec4( 1., 1., 1., 1. );
	float vuf;
	float af = modf( v * PackFactors.a, vuf );
	float bf = modf( vuf * ShiftRight8, vuf );
	float gf = modf( vuf * ShiftRight8, vuf );
	return vec4( vuf * Inv255, gf * PackUpscale, bf * PackUpscale, af );
}
vec3 packDepthToRGB( const in float v ) {
	if( v <= 0.0 )
		return vec3( 0., 0., 0. );
	if( v >= 1.0 )
		return vec3( 1., 1., 1. );
	float vuf;
	float bf = modf( v * PackFactors.b, vuf );
	float gf = modf( vuf * ShiftRight8, vuf );
	return vec3( vuf * Inv255, gf * PackUpscale, bf );
}
vec2 packDepthToRG( const in float v ) {
	if( v <= 0.0 )
		return vec2( 0., 0. );
	if( v >= 1.0 )
		return vec2( 1., 1. );
	float vuf;
	float gf = modf( v * 256., vuf );
	return vec2( vuf * Inv255, gf );
}
float unpackRGBAToDepth( const in vec4 v ) {
	return dot( v, UnpackFactors4 );
}
float unpackRGBToDepth( const in vec3 v ) {
	return dot( v, UnpackFactors3 );
}
float unpackRGToDepth( const in vec2 v ) {
	return v.r * UnpackFactors2.r + v.g * UnpackFactors2.g;
}
vec4 pack2HalfToRGBA( const in vec2 v ) {
	vec4 r = vec4( v.x, fract( v.x * 255.0 ), v.y, fract( v.y * 255.0 ) );
	return vec4( r.x - r.y / 255.0, r.y, r.z - r.w / 255.0, r.w );
}
vec2 unpackRGBATo2Half( const in vec4 v ) {
	return vec2( v.x + ( v.y / 255.0 ), v.z + ( v.w / 255.0 ) );
}
float viewZToOrthographicDepth( const in float viewZ, const in float near, const in float far ) {
	return ( viewZ + near ) / ( near - far );
}
float orthographicDepthToViewZ( const in float depth, const in float near, const in float far ) {
	#ifdef USE_REVERSED_DEPTH_BUFFER
	
		return depth * ( far - near ) - far;
	#else
		return depth * ( near - far ) - near;
	#endif
}
float viewZToPerspectiveDepth( const in float viewZ, const in float near, const in float far ) {
	return ( ( near + viewZ ) * far ) / ( ( far - near ) * viewZ );
}
float perspectiveDepthToViewZ( const in float depth, const in float near, const in float far ) {
	
	#ifdef USE_REVERSED_DEPTH_BUFFER
		return ( near * far ) / ( ( near - far ) * depth - near );
	#else
		return ( near * far ) / ( ( far - near ) * depth - far );
	#endif
}`,nS=`#ifdef PREMULTIPLIED_ALPHA
	gl_FragColor.rgb *= gl_FragColor.a;
#endif`,iS=`vec4 mvPosition = vec4( transformed, 1.0 );
#ifdef USE_BATCHING
	mvPosition = batchingMatrix * mvPosition;
#endif
#ifdef USE_INSTANCING
	mvPosition = instanceMatrix * mvPosition;
#endif
mvPosition = modelViewMatrix * mvPosition;
gl_Position = projectionMatrix * mvPosition;`,rS=`#ifdef DITHERING
	gl_FragColor.rgb = dithering( gl_FragColor.rgb );
#endif`,sS=`#ifdef DITHERING
	vec3 dithering( vec3 color ) {
		float grid_position = rand( gl_FragCoord.xy );
		vec3 dither_shift_RGB = vec3( 0.25 / 255.0, -0.25 / 255.0, 0.25 / 255.0 );
		dither_shift_RGB = mix( 2.0 * dither_shift_RGB, -2.0 * dither_shift_RGB, grid_position );
		return color + dither_shift_RGB;
	}
#endif`,oS=`float roughnessFactor = roughness;
#ifdef USE_ROUGHNESSMAP
	vec4 texelRoughness = texture2D( roughnessMap, vRoughnessMapUv );
	roughnessFactor *= texelRoughness.g;
#endif`,aS=`#ifdef USE_ROUGHNESSMAP
	uniform sampler2D roughnessMap;
#endif`,lS=`#if NUM_SPOT_LIGHT_COORDS > 0
	varying vec4 vSpotLightCoord[ NUM_SPOT_LIGHT_COORDS ];
#endif
#if NUM_SPOT_LIGHT_MAPS > 0
	uniform sampler2D spotLightMap[ NUM_SPOT_LIGHT_MAPS ];
#endif
#ifdef USE_SHADOWMAP
	#if NUM_DIR_LIGHT_SHADOWS > 0
		#if defined( SHADOWMAP_TYPE_PCF )
			uniform sampler2DShadow directionalShadowMap[ NUM_DIR_LIGHT_SHADOWS ];
		#else
			uniform sampler2D directionalShadowMap[ NUM_DIR_LIGHT_SHADOWS ];
		#endif
		varying vec4 vDirectionalShadowCoord[ NUM_DIR_LIGHT_SHADOWS ];
		struct DirectionalLightShadow {
			float shadowIntensity;
			float shadowBias;
			float shadowNormalBias;
			float shadowRadius;
			vec2 shadowMapSize;
		};
		uniform DirectionalLightShadow directionalLightShadows[ NUM_DIR_LIGHT_SHADOWS ];
	#endif
	#if NUM_SPOT_LIGHT_SHADOWS > 0
		#if defined( SHADOWMAP_TYPE_PCF )
			uniform sampler2DShadow spotShadowMap[ NUM_SPOT_LIGHT_SHADOWS ];
		#else
			uniform sampler2D spotShadowMap[ NUM_SPOT_LIGHT_SHADOWS ];
		#endif
		struct SpotLightShadow {
			float shadowIntensity;
			float shadowBias;
			float shadowNormalBias;
			float shadowRadius;
			vec2 shadowMapSize;
		};
		uniform SpotLightShadow spotLightShadows[ NUM_SPOT_LIGHT_SHADOWS ];
	#endif
	#if NUM_POINT_LIGHT_SHADOWS > 0
		#if defined( SHADOWMAP_TYPE_PCF )
			uniform samplerCubeShadow pointShadowMap[ NUM_POINT_LIGHT_SHADOWS ];
		#elif defined( SHADOWMAP_TYPE_BASIC )
			uniform samplerCube pointShadowMap[ NUM_POINT_LIGHT_SHADOWS ];
		#endif
		varying vec4 vPointShadowCoord[ NUM_POINT_LIGHT_SHADOWS ];
		struct PointLightShadow {
			float shadowIntensity;
			float shadowBias;
			float shadowNormalBias;
			float shadowRadius;
			vec2 shadowMapSize;
			float shadowCameraNear;
			float shadowCameraFar;
		};
		uniform PointLightShadow pointLightShadows[ NUM_POINT_LIGHT_SHADOWS ];
	#endif
	#if defined( SHADOWMAP_TYPE_PCF )
		float interleavedGradientNoise( vec2 position ) {
			return fract( 52.9829189 * fract( dot( position, vec2( 0.06711056, 0.00583715 ) ) ) );
		}
		vec2 vogelDiskSample( int sampleIndex, int samplesCount, float phi ) {
			const float goldenAngle = 2.399963229728653;
			float r = sqrt( ( float( sampleIndex ) + 0.5 ) / float( samplesCount ) );
			float theta = float( sampleIndex ) * goldenAngle + phi;
			return vec2( cos( theta ), sin( theta ) ) * r;
		}
	#endif
	#if defined( SHADOWMAP_TYPE_PCF )
		float getShadow( sampler2DShadow shadowMap, vec2 shadowMapSize, float shadowIntensity, float shadowBias, float shadowRadius, vec4 shadowCoord ) {
			float shadow = 1.0;
			shadowCoord.xyz /= shadowCoord.w;
			shadowCoord.z += shadowBias;
			bool inFrustum = shadowCoord.x >= 0.0 && shadowCoord.x <= 1.0 && shadowCoord.y >= 0.0 && shadowCoord.y <= 1.0;
			bool frustumTest = inFrustum && shadowCoord.z <= 1.0;
			if ( frustumTest ) {
				vec2 texelSize = vec2( 1.0 ) / shadowMapSize;
				float radius = shadowRadius * texelSize.x;
				float phi = interleavedGradientNoise( gl_FragCoord.xy ) * PI2;
				shadow = (
					texture( shadowMap, vec3( shadowCoord.xy + vogelDiskSample( 0, 5, phi ) * radius, shadowCoord.z ) ) +
					texture( shadowMap, vec3( shadowCoord.xy + vogelDiskSample( 1, 5, phi ) * radius, shadowCoord.z ) ) +
					texture( shadowMap, vec3( shadowCoord.xy + vogelDiskSample( 2, 5, phi ) * radius, shadowCoord.z ) ) +
					texture( shadowMap, vec3( shadowCoord.xy + vogelDiskSample( 3, 5, phi ) * radius, shadowCoord.z ) ) +
					texture( shadowMap, vec3( shadowCoord.xy + vogelDiskSample( 4, 5, phi ) * radius, shadowCoord.z ) )
				) * 0.2;
			}
			return mix( 1.0, shadow, shadowIntensity );
		}
	#elif defined( SHADOWMAP_TYPE_VSM )
		float getShadow( sampler2D shadowMap, vec2 shadowMapSize, float shadowIntensity, float shadowBias, float shadowRadius, vec4 shadowCoord ) {
			float shadow = 1.0;
			shadowCoord.xyz /= shadowCoord.w;
			#ifdef USE_REVERSED_DEPTH_BUFFER
				shadowCoord.z -= shadowBias;
			#else
				shadowCoord.z += shadowBias;
			#endif
			bool inFrustum = shadowCoord.x >= 0.0 && shadowCoord.x <= 1.0 && shadowCoord.y >= 0.0 && shadowCoord.y <= 1.0;
			bool frustumTest = inFrustum && shadowCoord.z <= 1.0;
			if ( frustumTest ) {
				vec2 distribution = texture2D( shadowMap, shadowCoord.xy ).rg;
				float mean = distribution.x;
				float variance = distribution.y * distribution.y;
				#ifdef USE_REVERSED_DEPTH_BUFFER
					float hard_shadow = step( mean, shadowCoord.z );
				#else
					float hard_shadow = step( shadowCoord.z, mean );
				#endif
				
				if ( hard_shadow == 1.0 ) {
					shadow = 1.0;
				} else {
					variance = max( variance, 0.0000001 );
					float d = shadowCoord.z - mean;
					float p_max = variance / ( variance + d * d );
					p_max = clamp( ( p_max - 0.3 ) / 0.65, 0.0, 1.0 );
					shadow = max( hard_shadow, p_max );
				}
			}
			return mix( 1.0, shadow, shadowIntensity );
		}
	#else
		float getShadow( sampler2D shadowMap, vec2 shadowMapSize, float shadowIntensity, float shadowBias, float shadowRadius, vec4 shadowCoord ) {
			float shadow = 1.0;
			shadowCoord.xyz /= shadowCoord.w;
			#ifdef USE_REVERSED_DEPTH_BUFFER
				shadowCoord.z -= shadowBias;
			#else
				shadowCoord.z += shadowBias;
			#endif
			bool inFrustum = shadowCoord.x >= 0.0 && shadowCoord.x <= 1.0 && shadowCoord.y >= 0.0 && shadowCoord.y <= 1.0;
			bool frustumTest = inFrustum && shadowCoord.z <= 1.0;
			if ( frustumTest ) {
				float depth = texture2D( shadowMap, shadowCoord.xy ).r;
				#ifdef USE_REVERSED_DEPTH_BUFFER
					shadow = step( depth, shadowCoord.z );
				#else
					shadow = step( shadowCoord.z, depth );
				#endif
			}
			return mix( 1.0, shadow, shadowIntensity );
		}
	#endif
	#if NUM_POINT_LIGHT_SHADOWS > 0
	#if defined( SHADOWMAP_TYPE_PCF )
	float getPointShadow( samplerCubeShadow shadowMap, vec2 shadowMapSize, float shadowIntensity, float shadowBias, float shadowRadius, vec4 shadowCoord, float shadowCameraNear, float shadowCameraFar ) {
		float shadow = 1.0;
		vec3 lightToPosition = shadowCoord.xyz;
		vec3 bd3D = normalize( lightToPosition );
		vec3 absVec = abs( lightToPosition );
		float viewSpaceZ = max( max( absVec.x, absVec.y ), absVec.z );
		if ( viewSpaceZ - shadowCameraFar <= 0.0 && viewSpaceZ - shadowCameraNear >= 0.0 ) {
			#ifdef USE_REVERSED_DEPTH_BUFFER
				float dp = ( shadowCameraNear * ( shadowCameraFar - viewSpaceZ ) ) / ( viewSpaceZ * ( shadowCameraFar - shadowCameraNear ) );
				dp -= shadowBias;
			#else
				float dp = ( shadowCameraFar * ( viewSpaceZ - shadowCameraNear ) ) / ( viewSpaceZ * ( shadowCameraFar - shadowCameraNear ) );
				dp += shadowBias;
			#endif
			float texelSize = shadowRadius / shadowMapSize.x;
			vec3 absDir = abs( bd3D );
			vec3 tangent = absDir.x > absDir.z ? vec3( 0.0, 1.0, 0.0 ) : vec3( 1.0, 0.0, 0.0 );
			tangent = normalize( cross( bd3D, tangent ) );
			vec3 bitangent = cross( bd3D, tangent );
			float phi = interleavedGradientNoise( gl_FragCoord.xy ) * PI2;
			vec2 sample0 = vogelDiskSample( 0, 5, phi );
			vec2 sample1 = vogelDiskSample( 1, 5, phi );
			vec2 sample2 = vogelDiskSample( 2, 5, phi );
			vec2 sample3 = vogelDiskSample( 3, 5, phi );
			vec2 sample4 = vogelDiskSample( 4, 5, phi );
			shadow = (
				texture( shadowMap, vec4( bd3D + ( tangent * sample0.x + bitangent * sample0.y ) * texelSize, dp ) ) +
				texture( shadowMap, vec4( bd3D + ( tangent * sample1.x + bitangent * sample1.y ) * texelSize, dp ) ) +
				texture( shadowMap, vec4( bd3D + ( tangent * sample2.x + bitangent * sample2.y ) * texelSize, dp ) ) +
				texture( shadowMap, vec4( bd3D + ( tangent * sample3.x + bitangent * sample3.y ) * texelSize, dp ) ) +
				texture( shadowMap, vec4( bd3D + ( tangent * sample4.x + bitangent * sample4.y ) * texelSize, dp ) )
			) * 0.2;
		}
		return mix( 1.0, shadow, shadowIntensity );
	}
	#elif defined( SHADOWMAP_TYPE_BASIC )
	float getPointShadow( samplerCube shadowMap, vec2 shadowMapSize, float shadowIntensity, float shadowBias, float shadowRadius, vec4 shadowCoord, float shadowCameraNear, float shadowCameraFar ) {
		float shadow = 1.0;
		vec3 lightToPosition = shadowCoord.xyz;
		vec3 absVec = abs( lightToPosition );
		float viewSpaceZ = max( max( absVec.x, absVec.y ), absVec.z );
		if ( viewSpaceZ - shadowCameraFar <= 0.0 && viewSpaceZ - shadowCameraNear >= 0.0 ) {
			float dp = ( shadowCameraFar * ( viewSpaceZ - shadowCameraNear ) ) / ( viewSpaceZ * ( shadowCameraFar - shadowCameraNear ) );
			dp += shadowBias;
			vec3 bd3D = normalize( lightToPosition );
			float depth = textureCube( shadowMap, bd3D ).r;
			#ifdef USE_REVERSED_DEPTH_BUFFER
				depth = 1.0 - depth;
			#endif
			shadow = step( dp, depth );
		}
		return mix( 1.0, shadow, shadowIntensity );
	}
	#endif
	#endif
#endif`,cS=`#if NUM_SPOT_LIGHT_COORDS > 0
	uniform mat4 spotLightMatrix[ NUM_SPOT_LIGHT_COORDS ];
	varying vec4 vSpotLightCoord[ NUM_SPOT_LIGHT_COORDS ];
#endif
#ifdef USE_SHADOWMAP
	#if NUM_DIR_LIGHT_SHADOWS > 0
		uniform mat4 directionalShadowMatrix[ NUM_DIR_LIGHT_SHADOWS ];
		varying vec4 vDirectionalShadowCoord[ NUM_DIR_LIGHT_SHADOWS ];
		struct DirectionalLightShadow {
			float shadowIntensity;
			float shadowBias;
			float shadowNormalBias;
			float shadowRadius;
			vec2 shadowMapSize;
		};
		uniform DirectionalLightShadow directionalLightShadows[ NUM_DIR_LIGHT_SHADOWS ];
	#endif
	#if NUM_SPOT_LIGHT_SHADOWS > 0
		struct SpotLightShadow {
			float shadowIntensity;
			float shadowBias;
			float shadowNormalBias;
			float shadowRadius;
			vec2 shadowMapSize;
		};
		uniform SpotLightShadow spotLightShadows[ NUM_SPOT_LIGHT_SHADOWS ];
	#endif
	#if NUM_POINT_LIGHT_SHADOWS > 0
		uniform mat4 pointShadowMatrix[ NUM_POINT_LIGHT_SHADOWS ];
		varying vec4 vPointShadowCoord[ NUM_POINT_LIGHT_SHADOWS ];
		struct PointLightShadow {
			float shadowIntensity;
			float shadowBias;
			float shadowNormalBias;
			float shadowRadius;
			vec2 shadowMapSize;
			float shadowCameraNear;
			float shadowCameraFar;
		};
		uniform PointLightShadow pointLightShadows[ NUM_POINT_LIGHT_SHADOWS ];
	#endif
#endif`,hS=`#if ( defined( USE_SHADOWMAP ) && ( NUM_DIR_LIGHT_SHADOWS > 0 || NUM_POINT_LIGHT_SHADOWS > 0 ) ) || ( NUM_SPOT_LIGHT_COORDS > 0 )
	#ifdef HAS_NORMAL
		vec3 shadowWorldNormal = transformNormalByInverseViewMatrix( transformedNormal, viewMatrix );
	#else
		vec3 shadowWorldNormal = vec3( 0.0 );
	#endif
	vec4 shadowWorldPosition;
#endif
#if defined( USE_SHADOWMAP )
	#if NUM_DIR_LIGHT_SHADOWS > 0
		#pragma unroll_loop_start
		for ( int i = 0; i < NUM_DIR_LIGHT_SHADOWS; i ++ ) {
			shadowWorldPosition = worldPosition + vec4( shadowWorldNormal * directionalLightShadows[ i ].shadowNormalBias, 0 );
			vDirectionalShadowCoord[ i ] = directionalShadowMatrix[ i ] * shadowWorldPosition;
		}
		#pragma unroll_loop_end
	#endif
	#if NUM_POINT_LIGHT_SHADOWS > 0
		#pragma unroll_loop_start
		for ( int i = 0; i < NUM_POINT_LIGHT_SHADOWS; i ++ ) {
			shadowWorldPosition = worldPosition + vec4( shadowWorldNormal * pointLightShadows[ i ].shadowNormalBias, 0 );
			vPointShadowCoord[ i ] = pointShadowMatrix[ i ] * shadowWorldPosition;
		}
		#pragma unroll_loop_end
	#endif
#endif
#if NUM_SPOT_LIGHT_COORDS > 0
	#pragma unroll_loop_start
	for ( int i = 0; i < NUM_SPOT_LIGHT_COORDS; i ++ ) {
		shadowWorldPosition = worldPosition;
		#if ( defined( USE_SHADOWMAP ) && UNROLLED_LOOP_INDEX < NUM_SPOT_LIGHT_SHADOWS )
			shadowWorldPosition.xyz += shadowWorldNormal * spotLightShadows[ i ].shadowNormalBias;
		#endif
		vSpotLightCoord[ i ] = spotLightMatrix[ i ] * shadowWorldPosition;
	}
	#pragma unroll_loop_end
#endif`,uS=`float getShadowMask() {
	float shadow = 1.0;
	#ifdef USE_SHADOWMAP
	#if NUM_DIR_LIGHT_SHADOWS > 0
	DirectionalLightShadow directionalLight;
	#pragma unroll_loop_start
	for ( int i = 0; i < NUM_DIR_LIGHT_SHADOWS; i ++ ) {
		directionalLight = directionalLightShadows[ i ];
		shadow *= receiveShadow ? getShadow( directionalShadowMap[ i ], directionalLight.shadowMapSize, directionalLight.shadowIntensity, directionalLight.shadowBias, directionalLight.shadowRadius, vDirectionalShadowCoord[ i ] ) : 1.0;
	}
	#pragma unroll_loop_end
	#endif
	#if NUM_SPOT_LIGHT_SHADOWS > 0
	SpotLightShadow spotLight;
	#pragma unroll_loop_start
	for ( int i = 0; i < NUM_SPOT_LIGHT_SHADOWS; i ++ ) {
		spotLight = spotLightShadows[ i ];
		shadow *= receiveShadow ? getShadow( spotShadowMap[ i ], spotLight.shadowMapSize, spotLight.shadowIntensity, spotLight.shadowBias, spotLight.shadowRadius, vSpotLightCoord[ i ] ) : 1.0;
	}
	#pragma unroll_loop_end
	#endif
	#if NUM_POINT_LIGHT_SHADOWS > 0 && ( defined( SHADOWMAP_TYPE_PCF ) || defined( SHADOWMAP_TYPE_BASIC ) )
	PointLightShadow pointLight;
	#pragma unroll_loop_start
	for ( int i = 0; i < NUM_POINT_LIGHT_SHADOWS; i ++ ) {
		pointLight = pointLightShadows[ i ];
		shadow *= receiveShadow ? getPointShadow( pointShadowMap[ i ], pointLight.shadowMapSize, pointLight.shadowIntensity, pointLight.shadowBias, pointLight.shadowRadius, vPointShadowCoord[ i ], pointLight.shadowCameraNear, pointLight.shadowCameraFar ) : 1.0;
	}
	#pragma unroll_loop_end
	#endif
	#endif
	return shadow;
}`,dS=`#ifdef USE_SKINNING
	mat4 boneMatX = getBoneMatrix( skinIndex.x );
	mat4 boneMatY = getBoneMatrix( skinIndex.y );
	mat4 boneMatZ = getBoneMatrix( skinIndex.z );
	mat4 boneMatW = getBoneMatrix( skinIndex.w );
#endif`,fS=`#ifdef USE_SKINNING
	uniform mat4 bindMatrix;
	uniform mat4 bindMatrixInverse;
	uniform highp sampler2D boneTexture;
	mat4 getBoneMatrix( const in float i ) {
		int size = textureSize( boneTexture, 0 ).x;
		int j = int( i ) * 4;
		int x = j % size;
		int y = j / size;
		vec4 v1 = texelFetch( boneTexture, ivec2( x, y ), 0 );
		vec4 v2 = texelFetch( boneTexture, ivec2( x + 1, y ), 0 );
		vec4 v3 = texelFetch( boneTexture, ivec2( x + 2, y ), 0 );
		vec4 v4 = texelFetch( boneTexture, ivec2( x + 3, y ), 0 );
		return mat4( v1, v2, v3, v4 );
	}
#endif`,pS=`#ifdef USE_SKINNING
	vec4 skinVertex = bindMatrix * vec4( transformed, 1.0 );
	vec4 skinned = vec4( 0.0 );
	skinned += boneMatX * skinVertex * skinWeight.x;
	skinned += boneMatY * skinVertex * skinWeight.y;
	skinned += boneMatZ * skinVertex * skinWeight.z;
	skinned += boneMatW * skinVertex * skinWeight.w;
	transformed = ( bindMatrixInverse * skinned ).xyz;
#endif`,mS=`#ifdef USE_SKINNING
	mat4 skinMatrix = mat4( 0.0 );
	skinMatrix += skinWeight.x * boneMatX;
	skinMatrix += skinWeight.y * boneMatY;
	skinMatrix += skinWeight.z * boneMatZ;
	skinMatrix += skinWeight.w * boneMatW;
	skinMatrix = bindMatrixInverse * skinMatrix * bindMatrix;
	objectNormal = vec4( skinMatrix * vec4( objectNormal, 0.0 ) ).xyz;
	#ifdef USE_TANGENT
		objectTangent = vec4( skinMatrix * vec4( objectTangent, 0.0 ) ).xyz;
	#endif
#endif`,gS=`float specularStrength;
#ifdef USE_SPECULARMAP
	vec4 texelSpecular = texture2D( specularMap, vSpecularMapUv );
	specularStrength = texelSpecular.r;
#else
	specularStrength = 1.0;
#endif`,xS=`#ifdef USE_SPECULARMAP
	uniform sampler2D specularMap;
#endif`,vS=`#if defined( TONE_MAPPING )
	gl_FragColor.rgb = toneMapping( gl_FragColor.rgb );
#endif`,yS=`#ifndef saturate
#define saturate( a ) clamp( a, 0.0, 1.0 )
#endif
uniform float toneMappingExposure;
vec3 LinearToneMapping( vec3 color ) {
	return saturate( toneMappingExposure * color );
}
vec3 ReinhardToneMapping( vec3 color ) {
	color *= toneMappingExposure;
	return saturate( color / ( vec3( 1.0 ) + color ) );
}
vec3 CineonToneMapping( vec3 color ) {
	color *= toneMappingExposure;
	color = max( vec3( 0.0 ), color - 0.004 );
	return pow( ( color * ( 6.2 * color + 0.5 ) ) / ( color * ( 6.2 * color + 1.7 ) + 0.06 ), vec3( 2.2 ) );
}
vec3 RRTAndODTFit( vec3 v ) {
	vec3 a = v * ( v + 0.0245786 ) - 0.000090537;
	vec3 b = v * ( 0.983729 * v + 0.4329510 ) + 0.238081;
	return a / b;
}
vec3 ACESFilmicToneMapping( vec3 color ) {
	const mat3 ACESInputMat = mat3(
		vec3( 0.59719, 0.07600, 0.02840 ),		vec3( 0.35458, 0.90834, 0.13383 ),
		vec3( 0.04823, 0.01566, 0.83777 )
	);
	const mat3 ACESOutputMat = mat3(
		vec3(  1.60475, -0.10208, -0.00327 ),		vec3( -0.53108,  1.10813, -0.07276 ),
		vec3( -0.07367, -0.00605,  1.07602 )
	);
	color *= toneMappingExposure / 0.6;
	color = ACESInputMat * color;
	color = RRTAndODTFit( color );
	color = ACESOutputMat * color;
	return saturate( color );
}
const mat3 LINEAR_REC2020_TO_LINEAR_SRGB = mat3(
	vec3( 1.6605, - 0.1246, - 0.0182 ),
	vec3( - 0.5876, 1.1329, - 0.1006 ),
	vec3( - 0.0728, - 0.0083, 1.1187 )
);
const mat3 LINEAR_SRGB_TO_LINEAR_REC2020 = mat3(
	vec3( 0.6274, 0.0691, 0.0164 ),
	vec3( 0.3293, 0.9195, 0.0880 ),
	vec3( 0.0433, 0.0113, 0.8956 )
);
vec3 agxDefaultContrastApprox( vec3 x ) {
	vec3 x2 = x * x;
	vec3 x4 = x2 * x2;
	return + 15.5 * x4 * x2
		- 40.14 * x4 * x
		+ 31.96 * x4
		- 6.868 * x2 * x
		+ 0.4298 * x2
		+ 0.1191 * x
		- 0.00232;
}
vec3 AgXToneMapping( vec3 color ) {
	const mat3 AgXInsetMatrix = mat3(
		vec3( 0.856627153315983, 0.137318972929847, 0.11189821299995 ),
		vec3( 0.0951212405381588, 0.761241990602591, 0.0767994186031903 ),
		vec3( 0.0482516061458583, 0.101439036467562, 0.811302368396859 )
	);
	const mat3 AgXOutsetMatrix = mat3(
		vec3( 1.1271005818144368, - 0.1413297634984383, - 0.14132976349843826 ),
		vec3( - 0.11060664309660323, 1.157823702216272, - 0.11060664309660294 ),
		vec3( - 0.016493938717834573, - 0.016493938717834257, 1.2519364065950405 )
	);
	const float AgxMinEv = - 12.47393;	const float AgxMaxEv = 4.026069;
	color *= toneMappingExposure;
	color = LINEAR_SRGB_TO_LINEAR_REC2020 * color;
	color = AgXInsetMatrix * color;
	color = max( color, 1e-10 );	color = log2( color );
	color = ( color - AgxMinEv ) / ( AgxMaxEv - AgxMinEv );
	color = clamp( color, 0.0, 1.0 );
	color = agxDefaultContrastApprox( color );
	color = AgXOutsetMatrix * color;
	color = pow( max( vec3( 0.0 ), color ), vec3( 2.2 ) );
	color = LINEAR_REC2020_TO_LINEAR_SRGB * color;
	color = clamp( color, 0.0, 1.0 );
	return color;
}
vec3 NeutralToneMapping( vec3 color ) {
	const float StartCompression = 0.8 - 0.04;
	const float Desaturation = 0.15;
	color *= toneMappingExposure;
	float x = min( color.r, min( color.g, color.b ) );
	float offset = x < 0.08 ? x - 6.25 * x * x : 0.04;
	color -= offset;
	float peak = max( color.r, max( color.g, color.b ) );
	if ( peak < StartCompression ) return color;
	float d = 1. - StartCompression;
	float newPeak = 1. - d * d / ( peak + d - StartCompression );
	color *= newPeak / peak;
	float g = 1. - 1. / ( Desaturation * ( peak - newPeak ) + 1. );
	return mix( color, vec3( newPeak ), g );
}
vec3 CustomToneMapping( vec3 color ) { return color; }`,bS=`#ifdef USE_TRANSMISSION
	material.transmission = transmission;
	material.transmissionAlpha = 1.0;
	material.thickness = thickness;
	material.attenuationDistance = attenuationDistance;
	material.attenuationColor = attenuationColor;
	#ifdef USE_TRANSMISSIONMAP
		material.transmission *= texture2D( transmissionMap, vTransmissionMapUv ).r;
	#endif
	#ifdef USE_THICKNESSMAP
		material.thickness *= texture2D( thicknessMap, vThicknessMapUv ).g;
	#endif
	vec3 pos = vWorldPosition;
	vec3 v = normalize( cameraPosition - pos );
	vec3 n = transformNormalByInverseViewMatrix( normal, viewMatrix );
	vec4 transmitted = getIBLVolumeRefraction(
		n, v, material.roughness, material.diffuseContribution, material.specularColorBlended, material.specularF90,
		pos, modelMatrix, viewMatrix, projectionMatrix, material.dispersion, material.ior, material.thickness,
		material.attenuationColor, material.attenuationDistance );
	material.transmissionAlpha = mix( material.transmissionAlpha, transmitted.a, material.transmission );
	totalDiffuse = mix( totalDiffuse, transmitted.rgb, material.transmission );
#endif`,MS=`#ifdef USE_TRANSMISSION
	uniform float transmission;
	uniform float thickness;
	uniform float attenuationDistance;
	uniform vec3 attenuationColor;
	#ifdef USE_TRANSMISSIONMAP
		uniform sampler2D transmissionMap;
	#endif
	#ifdef USE_THICKNESSMAP
		uniform sampler2D thicknessMap;
	#endif
	uniform vec2 transmissionSamplerSize;
	uniform sampler2D transmissionSamplerMap;
	uniform mat4 modelMatrix;
	uniform mat4 projectionMatrix;
	varying vec3 vWorldPosition;
	float w0( float a ) {
		return ( 1.0 / 6.0 ) * ( a * ( a * ( - a + 3.0 ) - 3.0 ) + 1.0 );
	}
	float w1( float a ) {
		return ( 1.0 / 6.0 ) * ( a *  a * ( 3.0 * a - 6.0 ) + 4.0 );
	}
	float w2( float a ){
		return ( 1.0 / 6.0 ) * ( a * ( a * ( - 3.0 * a + 3.0 ) + 3.0 ) + 1.0 );
	}
	float w3( float a ) {
		return ( 1.0 / 6.0 ) * ( a * a * a );
	}
	float g0( float a ) {
		return w0( a ) + w1( a );
	}
	float g1( float a ) {
		return w2( a ) + w3( a );
	}
	float h0( float a ) {
		return - 1.0 + w1( a ) / ( w0( a ) + w1( a ) );
	}
	float h1( float a ) {
		return 1.0 + w3( a ) / ( w2( a ) + w3( a ) );
	}
	vec4 bicubic( sampler2D tex, vec2 uv, vec4 texelSize, float lod ) {
		uv = uv * texelSize.zw + 0.5;
		vec2 iuv = floor( uv );
		vec2 fuv = fract( uv );
		float g0x = g0( fuv.x );
		float g1x = g1( fuv.x );
		float h0x = h0( fuv.x );
		float h1x = h1( fuv.x );
		float h0y = h0( fuv.y );
		float h1y = h1( fuv.y );
		vec2 p0 = ( vec2( iuv.x + h0x, iuv.y + h0y ) - 0.5 ) * texelSize.xy;
		vec2 p1 = ( vec2( iuv.x + h1x, iuv.y + h0y ) - 0.5 ) * texelSize.xy;
		vec2 p2 = ( vec2( iuv.x + h0x, iuv.y + h1y ) - 0.5 ) * texelSize.xy;
		vec2 p3 = ( vec2( iuv.x + h1x, iuv.y + h1y ) - 0.5 ) * texelSize.xy;
		return g0( fuv.y ) * ( g0x * textureLod( tex, p0, lod ) + g1x * textureLod( tex, p1, lod ) ) +
			g1( fuv.y ) * ( g0x * textureLod( tex, p2, lod ) + g1x * textureLod( tex, p3, lod ) );
	}
	vec4 textureBicubic( sampler2D sampler, vec2 uv, float lod ) {
		vec2 fLodSize = vec2( textureSize( sampler, int( lod ) ) );
		vec2 cLodSize = vec2( textureSize( sampler, int( lod + 1.0 ) ) );
		vec2 fLodSizeInv = 1.0 / fLodSize;
		vec2 cLodSizeInv = 1.0 / cLodSize;
		vec4 fSample = bicubic( sampler, uv, vec4( fLodSizeInv, fLodSize ), floor( lod ) );
		vec4 cSample = bicubic( sampler, uv, vec4( cLodSizeInv, cLodSize ), ceil( lod ) );
		return mix( fSample, cSample, fract( lod ) );
	}
	vec3 getVolumeTransmissionRay( const in vec3 n, const in vec3 v, const in float thickness, const in float ior, const in mat4 modelMatrix ) {
		vec3 refractionVector = refract( - v, normalize( n ), 1.0 / ior );
		vec3 modelScale;
		modelScale.x = length( vec3( modelMatrix[ 0 ].xyz ) );
		modelScale.y = length( vec3( modelMatrix[ 1 ].xyz ) );
		modelScale.z = length( vec3( modelMatrix[ 2 ].xyz ) );
		return normalize( refractionVector ) * thickness * modelScale;
	}
	float applyIorToRoughness( const in float roughness, const in float ior ) {
		return roughness * clamp( ior * 2.0 - 2.0, 0.0, 1.0 );
	}
	vec4 getTransmissionSample( const in vec2 fragCoord, const in float roughness, const in float ior ) {
		float lod = log2( transmissionSamplerSize.x ) * applyIorToRoughness( roughness, ior );
		return textureBicubic( transmissionSamplerMap, fragCoord.xy, lod );
	}
	vec3 volumeAttenuation( const in float transmissionDistance, const in vec3 attenuationColor, const in float attenuationDistance ) {
		if ( isinf( attenuationDistance ) ) {
			return vec3( 1.0 );
		} else {
			vec3 attenuationCoefficient = -log( attenuationColor ) / attenuationDistance;
			vec3 transmittance = exp( - attenuationCoefficient * transmissionDistance );			return transmittance;
		}
	}
	vec4 getIBLVolumeRefraction( const in vec3 n, const in vec3 v, const in float roughness, const in vec3 diffuseColor,
		const in vec3 specularColor, const in float specularF90, const in vec3 position, const in mat4 modelMatrix,
		const in mat4 viewMatrix, const in mat4 projMatrix, const in float dispersion, const in float ior, const in float thickness,
		const in vec3 attenuationColor, const in float attenuationDistance ) {
		vec4 transmittedLight;
		vec3 transmittance;
		#ifdef USE_DISPERSION
			float halfSpread = ( ior - 1.0 ) * 0.025 * dispersion;
			vec3 iors = vec3( ior - halfSpread, ior, ior + halfSpread );
			for ( int i = 0; i < 3; i ++ ) {
				vec3 transmissionRay = getVolumeTransmissionRay( n, v, thickness, iors[ i ], modelMatrix );
				vec3 refractedRayExit = position + transmissionRay;
				vec4 ndcPos = projMatrix * viewMatrix * vec4( refractedRayExit, 1.0 );
				vec2 refractionCoords = ndcPos.xy / ndcPos.w;
				refractionCoords += 1.0;
				refractionCoords /= 2.0;
				vec4 transmissionSample = getTransmissionSample( refractionCoords, roughness, iors[ i ] );
				transmittedLight[ i ] = transmissionSample[ i ];
				transmittedLight.a += transmissionSample.a;
				transmittance[ i ] = diffuseColor[ i ] * volumeAttenuation( length( transmissionRay ), attenuationColor, attenuationDistance )[ i ];
			}
			transmittedLight.a /= 3.0;
		#else
			vec3 transmissionRay = getVolumeTransmissionRay( n, v, thickness, ior, modelMatrix );
			vec3 refractedRayExit = position + transmissionRay;
			vec4 ndcPos = projMatrix * viewMatrix * vec4( refractedRayExit, 1.0 );
			vec2 refractionCoords = ndcPos.xy / ndcPos.w;
			refractionCoords += 1.0;
			refractionCoords /= 2.0;
			transmittedLight = getTransmissionSample( refractionCoords, roughness, ior );
			transmittance = diffuseColor * volumeAttenuation( length( transmissionRay ), attenuationColor, attenuationDistance );
		#endif
		vec3 attenuatedColor = transmittance * transmittedLight.rgb;
		vec3 F = EnvironmentBRDF( n, v, specularColor, specularF90, roughness );
		float transmittanceFactor = ( transmittance.r + transmittance.g + transmittance.b ) / 3.0;
		return vec4( ( 1.0 - F ) * attenuatedColor, 1.0 - ( 1.0 - transmittedLight.a ) * transmittanceFactor );
	}
#endif`,SS=`#if defined( USE_UV ) || defined( USE_ANISOTROPY )
	varying vec2 vUv;
#endif
#ifdef USE_MAP
	varying vec2 vMapUv;
#endif
#ifdef USE_ALPHAMAP
	varying vec2 vAlphaMapUv;
#endif
#ifdef USE_LIGHTMAP
	varying vec2 vLightMapUv;
#endif
#ifdef USE_AOMAP
	varying vec2 vAoMapUv;
#endif
#ifdef USE_BUMPMAP
	varying vec2 vBumpMapUv;
#endif
#ifdef USE_NORMALMAP
	varying vec2 vNormalMapUv;
#endif
#ifdef USE_EMISSIVEMAP
	varying vec2 vEmissiveMapUv;
#endif
#ifdef USE_METALNESSMAP
	varying vec2 vMetalnessMapUv;
#endif
#ifdef USE_ROUGHNESSMAP
	varying vec2 vRoughnessMapUv;
#endif
#ifdef USE_ANISOTROPYMAP
	varying vec2 vAnisotropyMapUv;
#endif
#ifdef USE_CLEARCOATMAP
	varying vec2 vClearcoatMapUv;
#endif
#ifdef USE_CLEARCOAT_NORMALMAP
	varying vec2 vClearcoatNormalMapUv;
#endif
#ifdef USE_CLEARCOAT_ROUGHNESSMAP
	varying vec2 vClearcoatRoughnessMapUv;
#endif
#ifdef USE_IRIDESCENCEMAP
	varying vec2 vIridescenceMapUv;
#endif
#ifdef USE_IRIDESCENCE_THICKNESSMAP
	varying vec2 vIridescenceThicknessMapUv;
#endif
#ifdef USE_SHEEN_COLORMAP
	varying vec2 vSheenColorMapUv;
#endif
#ifdef USE_SHEEN_ROUGHNESSMAP
	varying vec2 vSheenRoughnessMapUv;
#endif
#ifdef USE_SPECULARMAP
	varying vec2 vSpecularMapUv;
#endif
#ifdef USE_SPECULAR_COLORMAP
	varying vec2 vSpecularColorMapUv;
#endif
#ifdef USE_SPECULAR_INTENSITYMAP
	varying vec2 vSpecularIntensityMapUv;
#endif
#ifdef USE_TRANSMISSIONMAP
	uniform mat3 transmissionMapTransform;
	varying vec2 vTransmissionMapUv;
#endif
#ifdef USE_THICKNESSMAP
	uniform mat3 thicknessMapTransform;
	varying vec2 vThicknessMapUv;
#endif`,ES=`#if defined( USE_UV ) || defined( USE_ANISOTROPY )
	varying vec2 vUv;
#endif
#ifdef USE_MAP
	uniform mat3 mapTransform;
	varying vec2 vMapUv;
#endif
#ifdef USE_ALPHAMAP
	uniform mat3 alphaMapTransform;
	varying vec2 vAlphaMapUv;
#endif
#ifdef USE_LIGHTMAP
	uniform mat3 lightMapTransform;
	varying vec2 vLightMapUv;
#endif
#ifdef USE_AOMAP
	uniform mat3 aoMapTransform;
	varying vec2 vAoMapUv;
#endif
#ifdef USE_BUMPMAP
	uniform mat3 bumpMapTransform;
	varying vec2 vBumpMapUv;
#endif
#ifdef USE_NORMALMAP
	uniform mat3 normalMapTransform;
	varying vec2 vNormalMapUv;
#endif
#ifdef USE_DISPLACEMENTMAP
	uniform mat3 displacementMapTransform;
	varying vec2 vDisplacementMapUv;
#endif
#ifdef USE_EMISSIVEMAP
	uniform mat3 emissiveMapTransform;
	varying vec2 vEmissiveMapUv;
#endif
#ifdef USE_METALNESSMAP
	uniform mat3 metalnessMapTransform;
	varying vec2 vMetalnessMapUv;
#endif
#ifdef USE_ROUGHNESSMAP
	uniform mat3 roughnessMapTransform;
	varying vec2 vRoughnessMapUv;
#endif
#ifdef USE_ANISOTROPYMAP
	uniform mat3 anisotropyMapTransform;
	varying vec2 vAnisotropyMapUv;
#endif
#ifdef USE_CLEARCOATMAP
	uniform mat3 clearcoatMapTransform;
	varying vec2 vClearcoatMapUv;
#endif
#ifdef USE_CLEARCOAT_NORMALMAP
	uniform mat3 clearcoatNormalMapTransform;
	varying vec2 vClearcoatNormalMapUv;
#endif
#ifdef USE_CLEARCOAT_ROUGHNESSMAP
	uniform mat3 clearcoatRoughnessMapTransform;
	varying vec2 vClearcoatRoughnessMapUv;
#endif
#ifdef USE_SHEEN_COLORMAP
	uniform mat3 sheenColorMapTransform;
	varying vec2 vSheenColorMapUv;
#endif
#ifdef USE_SHEEN_ROUGHNESSMAP
	uniform mat3 sheenRoughnessMapTransform;
	varying vec2 vSheenRoughnessMapUv;
#endif
#ifdef USE_IRIDESCENCEMAP
	uniform mat3 iridescenceMapTransform;
	varying vec2 vIridescenceMapUv;
#endif
#ifdef USE_IRIDESCENCE_THICKNESSMAP
	uniform mat3 iridescenceThicknessMapTransform;
	varying vec2 vIridescenceThicknessMapUv;
#endif
#ifdef USE_SPECULARMAP
	uniform mat3 specularMapTransform;
	varying vec2 vSpecularMapUv;
#endif
#ifdef USE_SPECULAR_COLORMAP
	uniform mat3 specularColorMapTransform;
	varying vec2 vSpecularColorMapUv;
#endif
#ifdef USE_SPECULAR_INTENSITYMAP
	uniform mat3 specularIntensityMapTransform;
	varying vec2 vSpecularIntensityMapUv;
#endif
#ifdef USE_TRANSMISSIONMAP
	uniform mat3 transmissionMapTransform;
	varying vec2 vTransmissionMapUv;
#endif
#ifdef USE_THICKNESSMAP
	uniform mat3 thicknessMapTransform;
	varying vec2 vThicknessMapUv;
#endif`,_S=`#if defined( USE_UV ) || defined( USE_ANISOTROPY )
	vUv = vec3( uv, 1 ).xy;
#endif
#ifdef USE_MAP
	vMapUv = ( mapTransform * vec3( MAP_UV, 1 ) ).xy;
#endif
#ifdef USE_ALPHAMAP
	vAlphaMapUv = ( alphaMapTransform * vec3( ALPHAMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_LIGHTMAP
	vLightMapUv = ( lightMapTransform * vec3( LIGHTMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_AOMAP
	vAoMapUv = ( aoMapTransform * vec3( AOMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_BUMPMAP
	vBumpMapUv = ( bumpMapTransform * vec3( BUMPMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_NORMALMAP
	vNormalMapUv = ( normalMapTransform * vec3( NORMALMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_DISPLACEMENTMAP
	vDisplacementMapUv = ( displacementMapTransform * vec3( DISPLACEMENTMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_EMISSIVEMAP
	vEmissiveMapUv = ( emissiveMapTransform * vec3( EMISSIVEMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_METALNESSMAP
	vMetalnessMapUv = ( metalnessMapTransform * vec3( METALNESSMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_ROUGHNESSMAP
	vRoughnessMapUv = ( roughnessMapTransform * vec3( ROUGHNESSMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_ANISOTROPYMAP
	vAnisotropyMapUv = ( anisotropyMapTransform * vec3( ANISOTROPYMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_CLEARCOATMAP
	vClearcoatMapUv = ( clearcoatMapTransform * vec3( CLEARCOATMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_CLEARCOAT_NORMALMAP
	vClearcoatNormalMapUv = ( clearcoatNormalMapTransform * vec3( CLEARCOAT_NORMALMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_CLEARCOAT_ROUGHNESSMAP
	vClearcoatRoughnessMapUv = ( clearcoatRoughnessMapTransform * vec3( CLEARCOAT_ROUGHNESSMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_IRIDESCENCEMAP
	vIridescenceMapUv = ( iridescenceMapTransform * vec3( IRIDESCENCEMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_IRIDESCENCE_THICKNESSMAP
	vIridescenceThicknessMapUv = ( iridescenceThicknessMapTransform * vec3( IRIDESCENCE_THICKNESSMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_SHEEN_COLORMAP
	vSheenColorMapUv = ( sheenColorMapTransform * vec3( SHEEN_COLORMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_SHEEN_ROUGHNESSMAP
	vSheenRoughnessMapUv = ( sheenRoughnessMapTransform * vec3( SHEEN_ROUGHNESSMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_SPECULARMAP
	vSpecularMapUv = ( specularMapTransform * vec3( SPECULARMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_SPECULAR_COLORMAP
	vSpecularColorMapUv = ( specularColorMapTransform * vec3( SPECULAR_COLORMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_SPECULAR_INTENSITYMAP
	vSpecularIntensityMapUv = ( specularIntensityMapTransform * vec3( SPECULAR_INTENSITYMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_TRANSMISSIONMAP
	vTransmissionMapUv = ( transmissionMapTransform * vec3( TRANSMISSIONMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_THICKNESSMAP
	vThicknessMapUv = ( thicknessMapTransform * vec3( THICKNESSMAP_UV, 1 ) ).xy;
#endif`,TS=`#if defined( USE_ENVMAP ) || defined( DISTANCE ) || defined ( USE_SHADOWMAP ) || defined ( USE_TRANSMISSION ) || NUM_SPOT_LIGHT_COORDS > 0
	vec4 worldPosition = vec4( transformed, 1.0 );
	#ifdef USE_BATCHING
		worldPosition = batchingMatrix * worldPosition;
	#endif
	#ifdef USE_INSTANCING
		worldPosition = instanceMatrix * worldPosition;
	#endif
	worldPosition = modelMatrix * worldPosition;
#endif`,wS=`varying vec2 vUv;
uniform mat3 uvTransform;
void main() {
	vUv = ( uvTransform * vec3( uv, 1 ) ).xy;
	gl_Position = vec4( position.xy, 1.0, 1.0 );
}`,AS=`uniform sampler2D t2D;
uniform float backgroundIntensity;
varying vec2 vUv;
void main() {
	vec4 texColor = texture2D( t2D, vUv );
	#ifdef DECODE_VIDEO_TEXTURE
		texColor = vec4( mix( pow( texColor.rgb * 0.9478672986 + vec3( 0.0521327014 ), vec3( 2.4 ) ), texColor.rgb * 0.0773993808, vec3( lessThanEqual( texColor.rgb, vec3( 0.04045 ) ) ) ), texColor.w );
	#endif
	texColor.rgb *= backgroundIntensity;
	gl_FragColor = texColor;
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
}`,RS=`varying vec3 vWorldDirection;
#include <common>
void main() {
	vWorldDirection = transformDirection( position, modelMatrix );
	#include <begin_vertex>
	#include <project_vertex>
	gl_Position.z = gl_Position.w;
}`,CS=`#ifdef ENVMAP_TYPE_CUBE
	uniform samplerCube envMap;
#elif defined( ENVMAP_TYPE_CUBE_UV )
	uniform sampler2D envMap;
#endif
uniform float backgroundBlurriness;
uniform float backgroundIntensity;
uniform mat3 backgroundRotation;
varying vec3 vWorldDirection;
#include <cube_uv_reflection_fragment>
void main() {
	#ifdef ENVMAP_TYPE_CUBE
		vec4 texColor = textureCube( envMap, backgroundRotation * vWorldDirection );
	#elif defined( ENVMAP_TYPE_CUBE_UV )
		vec4 texColor = textureCubeUV( envMap, backgroundRotation * vWorldDirection, backgroundBlurriness );
	#else
		vec4 texColor = vec4( 0.0, 0.0, 0.0, 1.0 );
	#endif
	texColor.rgb *= backgroundIntensity;
	gl_FragColor = texColor;
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
}`,PS=`varying vec3 vWorldDirection;
#include <common>
void main() {
	vWorldDirection = transformDirection( position, modelMatrix );
	#include <begin_vertex>
	#include <project_vertex>
	gl_Position.z = gl_Position.w;
}`,LS=`uniform samplerCube tCube;
uniform float tFlip;
uniform float opacity;
varying vec3 vWorldDirection;
void main() {
	vec4 texColor = textureCube( tCube, vec3( tFlip * vWorldDirection.x, vWorldDirection.yz ) );
	gl_FragColor = texColor;
	gl_FragColor.a *= opacity;
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
}`,IS=`#include <common>
#include <batching_pars_vertex>
#include <uv_pars_vertex>
#include <displacementmap_pars_vertex>
#include <morphtarget_pars_vertex>
#include <skinning_pars_vertex>
#include <logdepthbuf_pars_vertex>
#include <clipping_planes_pars_vertex>
varying vec2 vHighPrecisionZW;
void main() {
	#include <uv_vertex>
	#include <batching_vertex>
	#include <skinbase_vertex>
	#include <morphinstance_vertex>
	#ifdef USE_DISPLACEMENTMAP
		#include <beginnormal_vertex>
		#include <morphnormal_vertex>
		#include <skinnormal_vertex>
	#endif
	#include <begin_vertex>
	#include <morphtarget_vertex>
	#include <skinning_vertex>
	#include <displacementmap_vertex>
	#include <project_vertex>
	#include <logdepthbuf_vertex>
	#include <clipping_planes_vertex>
	vHighPrecisionZW = gl_Position.zw;
}`,DS=`#if DEPTH_PACKING == 3200
	uniform float opacity;
#endif
#include <common>
#include <packing>
#include <uv_pars_fragment>
#include <map_pars_fragment>
#include <alphamap_pars_fragment>
#include <alphatest_pars_fragment>
#include <alphahash_pars_fragment>
#include <logdepthbuf_pars_fragment>
#include <clipping_planes_pars_fragment>
varying vec2 vHighPrecisionZW;
void main() {
	vec4 diffuseColor = vec4( 1.0 );
	#include <clipping_planes_fragment>
	#if DEPTH_PACKING == 3200
		diffuseColor.a = opacity;
	#endif
	#include <map_fragment>
	#include <alphamap_fragment>
	#include <alphatest_fragment>
	#include <alphahash_fragment>
	#include <logdepthbuf_fragment>
	#ifdef USE_REVERSED_DEPTH_BUFFER
		float fragCoordZ = vHighPrecisionZW[ 0 ] / vHighPrecisionZW[ 1 ];
	#else
		float fragCoordZ = 0.5 * vHighPrecisionZW[ 0 ] / vHighPrecisionZW[ 1 ] + 0.5;
	#endif
	#if DEPTH_PACKING == 3200
		gl_FragColor = vec4( vec3( 1.0 - fragCoordZ ), opacity );
	#elif DEPTH_PACKING == 3201
		gl_FragColor = packDepthToRGBA( fragCoordZ );
	#elif DEPTH_PACKING == 3202
		gl_FragColor = vec4( packDepthToRGB( fragCoordZ ), 1.0 );
	#elif DEPTH_PACKING == 3203
		gl_FragColor = vec4( packDepthToRG( fragCoordZ ), 0.0, 1.0 );
	#endif
}`,BS=`#define DISTANCE
varying vec3 vWorldPosition;
#include <common>
#include <batching_pars_vertex>
#include <uv_pars_vertex>
#include <displacementmap_pars_vertex>
#include <morphtarget_pars_vertex>
#include <skinning_pars_vertex>
#include <clipping_planes_pars_vertex>
void main() {
	#include <uv_vertex>
	#include <batching_vertex>
	#include <skinbase_vertex>
	#include <morphinstance_vertex>
	#ifdef USE_DISPLACEMENTMAP
		#include <beginnormal_vertex>
		#include <morphnormal_vertex>
		#include <skinnormal_vertex>
	#endif
	#include <begin_vertex>
	#include <morphtarget_vertex>
	#include <skinning_vertex>
	#include <displacementmap_vertex>
	#include <project_vertex>
	#include <worldpos_vertex>
	#include <clipping_planes_vertex>
	vWorldPosition = worldPosition.xyz;
}`,FS=`#define DISTANCE
uniform vec3 referencePosition;
uniform float nearDistance;
uniform float farDistance;
varying vec3 vWorldPosition;
#include <common>
#include <uv_pars_fragment>
#include <map_pars_fragment>
#include <alphamap_pars_fragment>
#include <alphatest_pars_fragment>
#include <alphahash_pars_fragment>
#include <clipping_planes_pars_fragment>
void main() {
	vec4 diffuseColor = vec4( 1.0 );
	#include <clipping_planes_fragment>
	#include <map_fragment>
	#include <alphamap_fragment>
	#include <alphatest_fragment>
	#include <alphahash_fragment>
	float dist = length( vWorldPosition - referencePosition );
	dist = ( dist - nearDistance ) / ( farDistance - nearDistance );
	dist = saturate( dist );
	gl_FragColor = vec4( dist, 0.0, 0.0, 1.0 );
}`,NS=`varying vec3 vWorldDirection;
#include <common>
void main() {
	vWorldDirection = transformDirection( position, modelMatrix );
	#include <begin_vertex>
	#include <project_vertex>
}`,OS=`uniform sampler2D tEquirect;
varying vec3 vWorldDirection;
#include <common>
void main() {
	vec3 direction = normalize( vWorldDirection );
	vec2 sampleUV = equirectUv( direction );
	gl_FragColor = texture2D( tEquirect, sampleUV );
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
}`,US=`uniform float scale;
attribute float lineDistance;
varying float vLineDistance;
#include <common>
#include <uv_pars_vertex>
#include <color_pars_vertex>
#include <fog_pars_vertex>
#include <morphtarget_pars_vertex>
#include <logdepthbuf_pars_vertex>
#include <clipping_planes_pars_vertex>
void main() {
	vLineDistance = scale * lineDistance;
	#include <uv_vertex>
	#include <color_vertex>
	#include <morphinstance_vertex>
	#include <morphcolor_vertex>
	#include <begin_vertex>
	#include <morphtarget_vertex>
	#include <project_vertex>
	#include <logdepthbuf_vertex>
	#include <clipping_planes_vertex>
	#include <fog_vertex>
}`,HS=`uniform vec3 diffuse;
uniform float opacity;
uniform float dashSize;
uniform float totalSize;
varying float vLineDistance;
#include <common>
#include <color_pars_fragment>
#include <uv_pars_fragment>
#include <map_pars_fragment>
#include <fog_pars_fragment>
#include <logdepthbuf_pars_fragment>
#include <clipping_planes_pars_fragment>
void main() {
	vec4 diffuseColor = vec4( diffuse, opacity );
	#include <clipping_planes_fragment>
	if ( mod( vLineDistance, totalSize ) > dashSize ) {
		discard;
	}
	vec3 outgoingLight = vec3( 0.0 );
	#include <logdepthbuf_fragment>
	#include <map_fragment>
	#include <color_fragment>
	outgoingLight = diffuseColor.rgb;
	#include <opaque_fragment>
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
	#include <fog_fragment>
	#include <premultiplied_alpha_fragment>
}`,zS=`#include <common>
#include <batching_pars_vertex>
#include <uv_pars_vertex>
#include <envmap_pars_vertex>
#include <color_pars_vertex>
#include <fog_pars_vertex>
#include <morphtarget_pars_vertex>
#include <skinning_pars_vertex>
#include <logdepthbuf_pars_vertex>
#include <clipping_planes_pars_vertex>
void main() {
	#include <uv_vertex>
	#include <color_vertex>
	#include <morphinstance_vertex>
	#include <morphcolor_vertex>
	#include <batching_vertex>
	#if defined ( USE_ENVMAP ) || defined ( USE_SKINNING )
		#include <beginnormal_vertex>
		#include <morphnormal_vertex>
		#include <skinbase_vertex>
		#include <skinnormal_vertex>
		#include <defaultnormal_vertex>
	#endif
	#include <begin_vertex>
	#include <morphtarget_vertex>
	#include <skinning_vertex>
	#include <project_vertex>
	#include <logdepthbuf_vertex>
	#include <clipping_planes_vertex>
	#include <worldpos_vertex>
	#include <envmap_vertex>
	#include <fog_vertex>
}`,kS=`uniform vec3 diffuse;
uniform float opacity;
#ifndef FLAT_SHADED
	varying vec3 vNormal;
#endif
#include <common>
#include <dithering_pars_fragment>
#include <color_pars_fragment>
#include <uv_pars_fragment>
#include <map_pars_fragment>
#include <alphamap_pars_fragment>
#include <alphatest_pars_fragment>
#include <alphahash_pars_fragment>
#include <aomap_pars_fragment>
#include <lightmap_pars_fragment>
#include <envmap_common_pars_fragment>
#include <envmap_pars_fragment>
#include <fog_pars_fragment>
#include <specularmap_pars_fragment>
#include <logdepthbuf_pars_fragment>
#include <clipping_planes_pars_fragment>
void main() {
	vec4 diffuseColor = vec4( diffuse, opacity );
	#include <clipping_planes_fragment>
	#include <logdepthbuf_fragment>
	#include <map_fragment>
	#include <color_fragment>
	#include <alphamap_fragment>
	#include <alphatest_fragment>
	#include <alphahash_fragment>
	#include <specularmap_fragment>
	ReflectedLight reflectedLight = ReflectedLight( vec3( 0.0 ), vec3( 0.0 ), vec3( 0.0 ), vec3( 0.0 ) );
	#ifdef USE_LIGHTMAP
		vec4 lightMapTexel = texture2D( lightMap, vLightMapUv );
		reflectedLight.indirectDiffuse += lightMapTexel.rgb * lightMapIntensity * RECIPROCAL_PI;
	#else
		reflectedLight.indirectDiffuse += vec3( 1.0 );
	#endif
	#include <aomap_fragment>
	reflectedLight.indirectDiffuse *= diffuseColor.rgb;
	vec3 outgoingLight = reflectedLight.indirectDiffuse;
	#include <envmap_fragment>
	#include <opaque_fragment>
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
	#include <fog_fragment>
	#include <premultiplied_alpha_fragment>
	#include <dithering_fragment>
}`,GS=`#define LAMBERT
varying vec3 vViewPosition;
#include <common>
#include <batching_pars_vertex>
#include <uv_pars_vertex>
#include <displacementmap_pars_vertex>
#include <envmap_pars_vertex>
#include <color_pars_vertex>
#include <fog_pars_vertex>
#include <normal_pars_vertex>
#include <morphtarget_pars_vertex>
#include <skinning_pars_vertex>
#include <shadowmap_pars_vertex>
#include <logdepthbuf_pars_vertex>
#include <clipping_planes_pars_vertex>
void main() {
	#include <uv_vertex>
	#include <color_vertex>
	#include <morphinstance_vertex>
	#include <morphcolor_vertex>
	#include <batching_vertex>
	#include <beginnormal_vertex>
	#include <morphnormal_vertex>
	#include <skinbase_vertex>
	#include <skinnormal_vertex>
	#include <defaultnormal_vertex>
	#include <normal_vertex>
	#include <begin_vertex>
	#include <morphtarget_vertex>
	#include <skinning_vertex>
	#include <displacementmap_vertex>
	#include <project_vertex>
	#include <logdepthbuf_vertex>
	#include <clipping_planes_vertex>
	vViewPosition = - mvPosition.xyz;
	#include <worldpos_vertex>
	#include <envmap_vertex>
	#include <shadowmap_vertex>
	#include <fog_vertex>
}`,VS=`#define LAMBERT
uniform vec3 diffuse;
uniform vec3 emissive;
uniform float opacity;
#include <common>
#include <dithering_pars_fragment>
#include <color_pars_fragment>
#include <uv_pars_fragment>
#include <map_pars_fragment>
#include <alphamap_pars_fragment>
#include <alphatest_pars_fragment>
#include <alphahash_pars_fragment>
#include <aomap_pars_fragment>
#include <lightmap_pars_fragment>
#include <emissivemap_pars_fragment>
#include <cube_uv_reflection_fragment>
#include <envmap_common_pars_fragment>
#include <envmap_pars_fragment>
#include <envmap_physical_pars_fragment>
#include <fog_pars_fragment>
#include <bsdfs>
#include <lights_pars_begin>
#include <normal_pars_fragment>
#include <lights_lambert_pars_fragment>
#include <shadowmap_pars_fragment>
#include <bumpmap_pars_fragment>
#include <normalmap_pars_fragment>
#include <specularmap_pars_fragment>
#include <logdepthbuf_pars_fragment>
#include <clipping_planes_pars_fragment>
void main() {
	vec4 diffuseColor = vec4( diffuse, opacity );
	#include <clipping_planes_fragment>
	ReflectedLight reflectedLight = ReflectedLight( vec3( 0.0 ), vec3( 0.0 ), vec3( 0.0 ), vec3( 0.0 ) );
	vec3 totalEmissiveRadiance = emissive;
	#include <logdepthbuf_fragment>
	#include <map_fragment>
	#include <color_fragment>
	#include <alphamap_fragment>
	#include <alphatest_fragment>
	#include <alphahash_fragment>
	#include <specularmap_fragment>
	#include <normal_fragment_begin>
	#include <normal_fragment_maps>
	#include <emissivemap_fragment>
	#include <lights_lambert_fragment>
	#include <lights_fragment_begin>
	#include <lights_fragment_maps>
	#include <lights_fragment_end>
	#include <aomap_fragment>
	vec3 outgoingLight = reflectedLight.directDiffuse + reflectedLight.indirectDiffuse + totalEmissiveRadiance;
	#include <envmap_fragment>
	#include <opaque_fragment>
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
	#include <fog_fragment>
	#include <premultiplied_alpha_fragment>
	#include <dithering_fragment>
}`,WS=`#define MATCAP
varying vec3 vViewPosition;
#include <common>
#include <batching_pars_vertex>
#include <uv_pars_vertex>
#include <color_pars_vertex>
#include <displacementmap_pars_vertex>
#include <fog_pars_vertex>
#include <normal_pars_vertex>
#include <morphtarget_pars_vertex>
#include <skinning_pars_vertex>
#include <logdepthbuf_pars_vertex>
#include <clipping_planes_pars_vertex>
void main() {
	#include <uv_vertex>
	#include <color_vertex>
	#include <morphinstance_vertex>
	#include <morphcolor_vertex>
	#include <batching_vertex>
	#include <beginnormal_vertex>
	#include <morphnormal_vertex>
	#include <skinbase_vertex>
	#include <skinnormal_vertex>
	#include <defaultnormal_vertex>
	#include <normal_vertex>
	#include <begin_vertex>
	#include <morphtarget_vertex>
	#include <skinning_vertex>
	#include <displacementmap_vertex>
	#include <project_vertex>
	#include <logdepthbuf_vertex>
	#include <clipping_planes_vertex>
	#include <fog_vertex>
	vViewPosition = - mvPosition.xyz;
}`,XS=`#define MATCAP
uniform vec3 diffuse;
uniform float opacity;
uniform sampler2D matcap;
varying vec3 vViewPosition;
#include <common>
#include <dithering_pars_fragment>
#include <color_pars_fragment>
#include <uv_pars_fragment>
#include <map_pars_fragment>
#include <alphamap_pars_fragment>
#include <alphatest_pars_fragment>
#include <alphahash_pars_fragment>
#include <fog_pars_fragment>
#include <normal_pars_fragment>
#include <bumpmap_pars_fragment>
#include <normalmap_pars_fragment>
#include <logdepthbuf_pars_fragment>
#include <clipping_planes_pars_fragment>
void main() {
	vec4 diffuseColor = vec4( diffuse, opacity );
	#include <clipping_planes_fragment>
	#include <logdepthbuf_fragment>
	#include <map_fragment>
	#include <color_fragment>
	#include <alphamap_fragment>
	#include <alphatest_fragment>
	#include <alphahash_fragment>
	#include <normal_fragment_begin>
	#include <normal_fragment_maps>
	vec3 viewDir = normalize( vViewPosition );
	vec3 x = normalize( vec3( viewDir.z, 0.0, - viewDir.x ) );
	vec3 y = cross( viewDir, x );
	vec2 uv = vec2( dot( x, normal ), dot( y, normal ) ) * 0.495 + 0.5;
	#ifdef USE_MATCAP
		vec4 matcapColor = texture2D( matcap, uv );
	#else
		vec4 matcapColor = vec4( vec3( mix( 0.2, 0.8, uv.y ) ), 1.0 );
	#endif
	vec3 outgoingLight = diffuseColor.rgb * matcapColor.rgb;
	#include <opaque_fragment>
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
	#include <fog_fragment>
	#include <premultiplied_alpha_fragment>
	#include <dithering_fragment>
}`,YS=`#define NORMAL
#if defined( FLAT_SHADED ) || defined( USE_BUMPMAP ) || defined( USE_NORMALMAP_TANGENTSPACE )
	varying vec3 vViewPosition;
#endif
#include <common>
#include <batching_pars_vertex>
#include <uv_pars_vertex>
#include <displacementmap_pars_vertex>
#include <normal_pars_vertex>
#include <morphtarget_pars_vertex>
#include <skinning_pars_vertex>
#include <logdepthbuf_pars_vertex>
#include <clipping_planes_pars_vertex>
void main() {
	#include <uv_vertex>
	#include <batching_vertex>
	#include <beginnormal_vertex>
	#include <morphinstance_vertex>
	#include <morphnormal_vertex>
	#include <skinbase_vertex>
	#include <skinnormal_vertex>
	#include <defaultnormal_vertex>
	#include <normal_vertex>
	#include <begin_vertex>
	#include <morphtarget_vertex>
	#include <skinning_vertex>
	#include <displacementmap_vertex>
	#include <project_vertex>
	#include <logdepthbuf_vertex>
	#include <clipping_planes_vertex>
#if defined( FLAT_SHADED ) || defined( USE_BUMPMAP ) || defined( USE_NORMALMAP_TANGENTSPACE )
	vViewPosition = - mvPosition.xyz;
#endif
}`,KS=`#define NORMAL
uniform float opacity;
#if defined( FLAT_SHADED ) || defined( USE_BUMPMAP ) || defined( USE_NORMALMAP_TANGENTSPACE )
	varying vec3 vViewPosition;
#endif
#include <uv_pars_fragment>
#include <normal_pars_fragment>
#include <bumpmap_pars_fragment>
#include <normalmap_pars_fragment>
#include <logdepthbuf_pars_fragment>
#include <clipping_planes_pars_fragment>
void main() {
	vec4 diffuseColor = vec4( 0.0, 0.0, 0.0, opacity );
	#include <clipping_planes_fragment>
	#include <logdepthbuf_fragment>
	#include <normal_fragment_begin>
	#include <normal_fragment_maps>
	gl_FragColor = vec4( normalize( normal ) * 0.5 + 0.5, diffuseColor.a );
	#ifdef OPAQUE
		gl_FragColor.a = 1.0;
	#endif
}`,qS=`#define PHONG
varying vec3 vViewPosition;
#include <common>
#include <batching_pars_vertex>
#include <uv_pars_vertex>
#include <displacementmap_pars_vertex>
#include <envmap_pars_vertex>
#include <color_pars_vertex>
#include <fog_pars_vertex>
#include <normal_pars_vertex>
#include <morphtarget_pars_vertex>
#include <skinning_pars_vertex>
#include <shadowmap_pars_vertex>
#include <logdepthbuf_pars_vertex>
#include <clipping_planes_pars_vertex>
void main() {
	#include <uv_vertex>
	#include <color_vertex>
	#include <morphcolor_vertex>
	#include <batching_vertex>
	#include <beginnormal_vertex>
	#include <morphinstance_vertex>
	#include <morphnormal_vertex>
	#include <skinbase_vertex>
	#include <skinnormal_vertex>
	#include <defaultnormal_vertex>
	#include <normal_vertex>
	#include <begin_vertex>
	#include <morphtarget_vertex>
	#include <skinning_vertex>
	#include <displacementmap_vertex>
	#include <project_vertex>
	#include <logdepthbuf_vertex>
	#include <clipping_planes_vertex>
	vViewPosition = - mvPosition.xyz;
	#include <worldpos_vertex>
	#include <envmap_vertex>
	#include <shadowmap_vertex>
	#include <fog_vertex>
}`,ZS=`#define PHONG
uniform vec3 diffuse;
uniform vec3 emissive;
uniform vec3 specular;
uniform float shininess;
uniform float opacity;
#include <common>
#include <dithering_pars_fragment>
#include <color_pars_fragment>
#include <uv_pars_fragment>
#include <map_pars_fragment>
#include <alphamap_pars_fragment>
#include <alphatest_pars_fragment>
#include <alphahash_pars_fragment>
#include <aomap_pars_fragment>
#include <lightmap_pars_fragment>
#include <emissivemap_pars_fragment>
#include <cube_uv_reflection_fragment>
#include <envmap_common_pars_fragment>
#include <envmap_pars_fragment>
#include <envmap_physical_pars_fragment>
#include <fog_pars_fragment>
#include <bsdfs>
#include <lights_pars_begin>
#include <normal_pars_fragment>
#include <lights_phong_pars_fragment>
#include <shadowmap_pars_fragment>
#include <bumpmap_pars_fragment>
#include <normalmap_pars_fragment>
#include <specularmap_pars_fragment>
#include <logdepthbuf_pars_fragment>
#include <clipping_planes_pars_fragment>
void main() {
	vec4 diffuseColor = vec4( diffuse, opacity );
	#include <clipping_planes_fragment>
	ReflectedLight reflectedLight = ReflectedLight( vec3( 0.0 ), vec3( 0.0 ), vec3( 0.0 ), vec3( 0.0 ) );
	vec3 totalEmissiveRadiance = emissive;
	#include <logdepthbuf_fragment>
	#include <map_fragment>
	#include <color_fragment>
	#include <alphamap_fragment>
	#include <alphatest_fragment>
	#include <alphahash_fragment>
	#include <specularmap_fragment>
	#include <normal_fragment_begin>
	#include <normal_fragment_maps>
	#include <emissivemap_fragment>
	#include <lights_phong_fragment>
	#include <lights_fragment_begin>
	#include <lights_fragment_maps>
	#include <lights_fragment_end>
	#include <aomap_fragment>
	vec3 outgoingLight = reflectedLight.directDiffuse + reflectedLight.indirectDiffuse + reflectedLight.directSpecular + reflectedLight.indirectSpecular + totalEmissiveRadiance;
	#include <envmap_fragment>
	#include <opaque_fragment>
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
	#include <fog_fragment>
	#include <premultiplied_alpha_fragment>
	#include <dithering_fragment>
}`,jS=`#define STANDARD
varying vec3 vViewPosition;
#ifdef USE_TRANSMISSION
	varying vec3 vWorldPosition;
#endif
#include <common>
#include <batching_pars_vertex>
#include <uv_pars_vertex>
#include <displacementmap_pars_vertex>
#include <color_pars_vertex>
#include <fog_pars_vertex>
#include <normal_pars_vertex>
#include <morphtarget_pars_vertex>
#include <skinning_pars_vertex>
#include <shadowmap_pars_vertex>
#include <logdepthbuf_pars_vertex>
#include <clipping_planes_pars_vertex>
void main() {
	#include <uv_vertex>
	#include <color_vertex>
	#include <morphinstance_vertex>
	#include <morphcolor_vertex>
	#include <batching_vertex>
	#include <beginnormal_vertex>
	#include <morphnormal_vertex>
	#include <skinbase_vertex>
	#include <skinnormal_vertex>
	#include <defaultnormal_vertex>
	#include <normal_vertex>
	#include <begin_vertex>
	#include <morphtarget_vertex>
	#include <skinning_vertex>
	#include <displacementmap_vertex>
	#include <project_vertex>
	#include <logdepthbuf_vertex>
	#include <clipping_planes_vertex>
	vViewPosition = - mvPosition.xyz;
	#include <worldpos_vertex>
	#include <shadowmap_vertex>
	#include <fog_vertex>
#ifdef USE_TRANSMISSION
	vWorldPosition = worldPosition.xyz;
#endif
}`,JS=`#define STANDARD
#ifdef PHYSICAL
	#define IOR
	#define USE_SPECULAR
#endif
uniform vec3 diffuse;
uniform vec3 emissive;
uniform float roughness;
uniform float metalness;
uniform float opacity;
#ifdef IOR
	uniform float ior;
#endif
#ifdef USE_SPECULAR
	uniform float specularIntensity;
	uniform vec3 specularColor;
	#ifdef USE_SPECULAR_COLORMAP
		uniform sampler2D specularColorMap;
	#endif
	#ifdef USE_SPECULAR_INTENSITYMAP
		uniform sampler2D specularIntensityMap;
	#endif
#endif
#ifdef USE_CLEARCOAT
	uniform float clearcoat;
	uniform float clearcoatRoughness;
#endif
#ifdef USE_DISPERSION
	uniform float dispersion;
#endif
#ifdef USE_IRIDESCENCE
	uniform float iridescence;
	uniform float iridescenceIOR;
	uniform float iridescenceThicknessMinimum;
	uniform float iridescenceThicknessMaximum;
#endif
#ifdef USE_SHEEN
	uniform vec3 sheenColor;
	uniform float sheenRoughness;
	#ifdef USE_SHEEN_COLORMAP
		uniform sampler2D sheenColorMap;
	#endif
	#ifdef USE_SHEEN_ROUGHNESSMAP
		uniform sampler2D sheenRoughnessMap;
	#endif
#endif
#ifdef USE_ANISOTROPY
	uniform vec2 anisotropyVector;
	#ifdef USE_ANISOTROPYMAP
		uniform sampler2D anisotropyMap;
	#endif
#endif
varying vec3 vViewPosition;
#include <common>
#include <dithering_pars_fragment>
#include <color_pars_fragment>
#include <uv_pars_fragment>
#include <map_pars_fragment>
#include <alphamap_pars_fragment>
#include <alphatest_pars_fragment>
#include <alphahash_pars_fragment>
#include <aomap_pars_fragment>
#include <lightmap_pars_fragment>
#include <emissivemap_pars_fragment>
#include <iridescence_fragment>
#include <cube_uv_reflection_fragment>
#include <envmap_common_pars_fragment>
#include <envmap_physical_pars_fragment>
#include <fog_pars_fragment>
#include <lights_pars_begin>
#include <normal_pars_fragment>
#include <lights_physical_pars_fragment>
#include <transmission_pars_fragment>
#include <shadowmap_pars_fragment>
#include <bumpmap_pars_fragment>
#include <normalmap_pars_fragment>
#include <clearcoat_pars_fragment>
#include <iridescence_pars_fragment>
#include <roughnessmap_pars_fragment>
#include <metalnessmap_pars_fragment>
#include <logdepthbuf_pars_fragment>
#include <clipping_planes_pars_fragment>
void main() {
	vec4 diffuseColor = vec4( diffuse, opacity );
	#include <clipping_planes_fragment>
	ReflectedLight reflectedLight = ReflectedLight( vec3( 0.0 ), vec3( 0.0 ), vec3( 0.0 ), vec3( 0.0 ) );
	vec3 totalEmissiveRadiance = emissive;
	#include <logdepthbuf_fragment>
	#include <map_fragment>
	#include <color_fragment>
	#include <alphamap_fragment>
	#include <alphatest_fragment>
	#include <alphahash_fragment>
	#include <roughnessmap_fragment>
	#include <metalnessmap_fragment>
	#include <normal_fragment_begin>
	#include <normal_fragment_maps>
	#include <clearcoat_normal_fragment_begin>
	#include <clearcoat_normal_fragment_maps>
	#include <emissivemap_fragment>
	#include <lights_physical_fragment>
	#include <lights_fragment_begin>
	#include <lights_fragment_maps>
	#include <lights_fragment_end>
	#include <aomap_fragment>
	vec3 totalDiffuse = reflectedLight.directDiffuse + reflectedLight.indirectDiffuse;
	vec3 totalSpecular = reflectedLight.directSpecular + reflectedLight.indirectSpecular;
	#include <transmission_fragment>
	vec3 outgoingLight = totalDiffuse + totalSpecular + totalEmissiveRadiance;
	#ifdef USE_SHEEN
 
		outgoingLight = outgoingLight + sheenSpecularDirect + sheenSpecularIndirect;
 
 	#endif
	#ifdef USE_CLEARCOAT
		float dotNVcc = saturate( dot( geometryClearcoatNormal, geometryViewDir ) );
		vec3 Fcc = F_Schlick( material.clearcoatF0, material.clearcoatF90, dotNVcc );
		outgoingLight = outgoingLight * ( 1.0 - material.clearcoat * Fcc ) + ( clearcoatSpecularDirect + clearcoatSpecularIndirect ) * material.clearcoat;
	#endif
	#include <opaque_fragment>
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
	#include <fog_fragment>
	#include <premultiplied_alpha_fragment>
	#include <dithering_fragment>
}`,QS=`#define TOON
varying vec3 vViewPosition;
#include <common>
#include <batching_pars_vertex>
#include <uv_pars_vertex>
#include <displacementmap_pars_vertex>
#include <color_pars_vertex>
#include <fog_pars_vertex>
#include <normal_pars_vertex>
#include <morphtarget_pars_vertex>
#include <skinning_pars_vertex>
#include <shadowmap_pars_vertex>
#include <logdepthbuf_pars_vertex>
#include <clipping_planes_pars_vertex>
void main() {
	#include <uv_vertex>
	#include <color_vertex>
	#include <morphinstance_vertex>
	#include <morphcolor_vertex>
	#include <batching_vertex>
	#include <beginnormal_vertex>
	#include <morphnormal_vertex>
	#include <skinbase_vertex>
	#include <skinnormal_vertex>
	#include <defaultnormal_vertex>
	#include <normal_vertex>
	#include <begin_vertex>
	#include <morphtarget_vertex>
	#include <skinning_vertex>
	#include <displacementmap_vertex>
	#include <project_vertex>
	#include <logdepthbuf_vertex>
	#include <clipping_planes_vertex>
	vViewPosition = - mvPosition.xyz;
	#include <worldpos_vertex>
	#include <shadowmap_vertex>
	#include <fog_vertex>
}`,$S=`#define TOON
uniform vec3 diffuse;
uniform vec3 emissive;
uniform float opacity;
#include <common>
#include <dithering_pars_fragment>
#include <color_pars_fragment>
#include <uv_pars_fragment>
#include <map_pars_fragment>
#include <alphamap_pars_fragment>
#include <alphatest_pars_fragment>
#include <alphahash_pars_fragment>
#include <aomap_pars_fragment>
#include <lightmap_pars_fragment>
#include <emissivemap_pars_fragment>
#include <gradientmap_pars_fragment>
#include <fog_pars_fragment>
#include <bsdfs>
#include <lights_pars_begin>
#include <normal_pars_fragment>
#include <lights_toon_pars_fragment>
#include <shadowmap_pars_fragment>
#include <bumpmap_pars_fragment>
#include <normalmap_pars_fragment>
#include <logdepthbuf_pars_fragment>
#include <clipping_planes_pars_fragment>
void main() {
	vec4 diffuseColor = vec4( diffuse, opacity );
	#include <clipping_planes_fragment>
	ReflectedLight reflectedLight = ReflectedLight( vec3( 0.0 ), vec3( 0.0 ), vec3( 0.0 ), vec3( 0.0 ) );
	vec3 totalEmissiveRadiance = emissive;
	#include <logdepthbuf_fragment>
	#include <map_fragment>
	#include <color_fragment>
	#include <alphamap_fragment>
	#include <alphatest_fragment>
	#include <alphahash_fragment>
	#include <normal_fragment_begin>
	#include <normal_fragment_maps>
	#include <emissivemap_fragment>
	#include <lights_toon_fragment>
	#include <lights_fragment_begin>
	#include <lights_fragment_maps>
	#include <lights_fragment_end>
	#include <aomap_fragment>
	vec3 outgoingLight = reflectedLight.directDiffuse + reflectedLight.indirectDiffuse + totalEmissiveRadiance;
	#include <opaque_fragment>
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
	#include <fog_fragment>
	#include <premultiplied_alpha_fragment>
	#include <dithering_fragment>
}`,eE=`uniform float size;
uniform float scale;
#include <common>
#include <color_pars_vertex>
#include <fog_pars_vertex>
#include <morphtarget_pars_vertex>
#include <logdepthbuf_pars_vertex>
#include <clipping_planes_pars_vertex>
#ifdef USE_POINTS_UV
	varying vec2 vUv;
	uniform mat3 uvTransform;
#endif
void main() {
	#ifdef USE_POINTS_UV
		vUv = ( uvTransform * vec3( uv, 1 ) ).xy;
	#endif
	#include <color_vertex>
	#include <morphinstance_vertex>
	#include <morphcolor_vertex>
	#include <begin_vertex>
	#include <morphtarget_vertex>
	#include <project_vertex>
	gl_PointSize = size;
	#ifdef USE_SIZEATTENUATION
		bool isPerspective = isPerspectiveMatrix( projectionMatrix );
		if ( isPerspective ) gl_PointSize *= ( scale / - mvPosition.z );
	#endif
	#include <logdepthbuf_vertex>
	#include <clipping_planes_vertex>
	#include <worldpos_vertex>
	#include <fog_vertex>
}`,tE=`uniform vec3 diffuse;
uniform float opacity;
#include <common>
#include <color_pars_fragment>
#include <map_particle_pars_fragment>
#include <alphatest_pars_fragment>
#include <alphahash_pars_fragment>
#include <fog_pars_fragment>
#include <logdepthbuf_pars_fragment>
#include <clipping_planes_pars_fragment>
void main() {
	vec4 diffuseColor = vec4( diffuse, opacity );
	#include <clipping_planes_fragment>
	vec3 outgoingLight = vec3( 0.0 );
	#include <logdepthbuf_fragment>
	#include <map_particle_fragment>
	#include <color_fragment>
	#include <alphatest_fragment>
	#include <alphahash_fragment>
	outgoingLight = diffuseColor.rgb;
	#include <opaque_fragment>
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
	#include <fog_fragment>
	#include <premultiplied_alpha_fragment>
}`,nE=`#include <common>
#include <batching_pars_vertex>
#include <fog_pars_vertex>
#include <morphtarget_pars_vertex>
#include <skinning_pars_vertex>
#include <logdepthbuf_pars_vertex>
#include <shadowmap_pars_vertex>
void main() {
	#include <batching_vertex>
	#include <beginnormal_vertex>
	#include <morphinstance_vertex>
	#include <morphnormal_vertex>
	#include <skinbase_vertex>
	#include <skinnormal_vertex>
	#include <defaultnormal_vertex>
	#include <begin_vertex>
	#include <morphtarget_vertex>
	#include <skinning_vertex>
	#include <project_vertex>
	#include <logdepthbuf_vertex>
	#include <worldpos_vertex>
	#include <shadowmap_vertex>
	#include <fog_vertex>
}`,iE=`uniform vec3 color;
uniform float opacity;
#include <common>
#include <fog_pars_fragment>
#include <bsdfs>
#include <lights_pars_begin>
#include <logdepthbuf_pars_fragment>
#include <shadowmap_pars_fragment>
#include <shadowmask_pars_fragment>
void main() {
	#include <logdepthbuf_fragment>
	gl_FragColor = vec4( color, opacity * ( 1.0 - getShadowMask() ) );
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
	#include <fog_fragment>
	#include <premultiplied_alpha_fragment>
}`,rE=`uniform float rotation;
uniform vec2 center;
#include <common>
#include <uv_pars_vertex>
#include <fog_pars_vertex>
#include <logdepthbuf_pars_vertex>
#include <clipping_planes_pars_vertex>
void main() {
	#include <uv_vertex>
	vec4 mvPosition = modelViewMatrix[ 3 ];
	vec2 scale = vec2( length( modelMatrix[ 0 ].xyz ), length( modelMatrix[ 1 ].xyz ) );
	#ifndef USE_SIZEATTENUATION
		bool isPerspective = isPerspectiveMatrix( projectionMatrix );
		if ( isPerspective ) scale *= - mvPosition.z;
	#endif
	vec2 alignedPosition = ( position.xy - ( center - vec2( 0.5 ) ) ) * scale;
	vec2 rotatedPosition;
	rotatedPosition.x = cos( rotation ) * alignedPosition.x - sin( rotation ) * alignedPosition.y;
	rotatedPosition.y = sin( rotation ) * alignedPosition.x + cos( rotation ) * alignedPosition.y;
	mvPosition.xy += rotatedPosition;
	gl_Position = projectionMatrix * mvPosition;
	#include <logdepthbuf_vertex>
	#include <clipping_planes_vertex>
	#include <fog_vertex>
}`,sE=`uniform vec3 diffuse;
uniform float opacity;
#include <common>
#include <uv_pars_fragment>
#include <map_pars_fragment>
#include <alphamap_pars_fragment>
#include <alphatest_pars_fragment>
#include <alphahash_pars_fragment>
#include <fog_pars_fragment>
#include <logdepthbuf_pars_fragment>
#include <clipping_planes_pars_fragment>
void main() {
	vec4 diffuseColor = vec4( diffuse, opacity );
	#include <clipping_planes_fragment>
	vec3 outgoingLight = vec3( 0.0 );
	#include <logdepthbuf_fragment>
	#include <map_fragment>
	#include <alphamap_fragment>
	#include <alphatest_fragment>
	#include <alphahash_fragment>
	outgoingLight = diffuseColor.rgb;
	#include <opaque_fragment>
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
	#include <fog_fragment>
}`,ft={alphahash_fragment:wb,alphahash_pars_fragment:Ab,alphamap_fragment:Rb,alphamap_pars_fragment:Cb,alphatest_fragment:Pb,alphatest_pars_fragment:Lb,aomap_fragment:Ib,aomap_pars_fragment:Db,batching_pars_vertex:Bb,batching_vertex:Fb,begin_vertex:Nb,beginnormal_vertex:Ob,bsdfs:Ub,iridescence_fragment:Hb,bumpmap_pars_fragment:zb,clipping_planes_fragment:kb,clipping_planes_pars_fragment:Gb,clipping_planes_pars_vertex:Vb,clipping_planes_vertex:Wb,color_fragment:Xb,color_pars_fragment:Yb,color_pars_vertex:Kb,color_vertex:qb,common:Zb,cube_uv_reflection_fragment:jb,defaultnormal_vertex:Jb,displacementmap_pars_vertex:Qb,displacementmap_vertex:$b,emissivemap_fragment:eM,emissivemap_pars_fragment:tM,colorspace_fragment:nM,colorspace_pars_fragment:iM,envmap_fragment:rM,envmap_common_pars_fragment:sM,envmap_pars_fragment:oM,envmap_pars_vertex:aM,envmap_physical_pars_fragment:vM,envmap_vertex:lM,fog_vertex:cM,fog_pars_vertex:hM,fog_fragment:uM,fog_pars_fragment:dM,gradientmap_pars_fragment:fM,lightmap_pars_fragment:pM,lights_lambert_fragment:mM,lights_lambert_pars_fragment:gM,lights_pars_begin:xM,lights_toon_fragment:yM,lights_toon_pars_fragment:bM,lights_phong_fragment:MM,lights_phong_pars_fragment:SM,lights_physical_fragment:EM,lights_physical_pars_fragment:_M,lights_fragment_begin:TM,lights_fragment_maps:wM,lights_fragment_end:AM,lightprobes_pars_fragment:RM,logdepthbuf_fragment:CM,logdepthbuf_pars_fragment:PM,logdepthbuf_pars_vertex:LM,logdepthbuf_vertex:IM,map_fragment:DM,map_pars_fragment:BM,map_particle_fragment:FM,map_particle_pars_fragment:NM,metalnessmap_fragment:OM,metalnessmap_pars_fragment:UM,morphinstance_vertex:HM,morphcolor_vertex:zM,morphnormal_vertex:kM,morphtarget_pars_vertex:GM,morphtarget_vertex:VM,normal_fragment_begin:WM,normal_fragment_maps:XM,normal_pars_fragment:YM,normal_pars_vertex:KM,normal_vertex:qM,normalmap_pars_fragment:ZM,clearcoat_normal_fragment_begin:jM,clearcoat_normal_fragment_maps:JM,clearcoat_pars_fragment:QM,iridescence_pars_fragment:$M,opaque_fragment:eS,packing:tS,premultiplied_alpha_fragment:nS,project_vertex:iS,dithering_fragment:rS,dithering_pars_fragment:sS,roughnessmap_fragment:oS,roughnessmap_pars_fragment:aS,shadowmap_pars_fragment:lS,shadowmap_pars_vertex:cS,shadowmap_vertex:hS,shadowmask_pars_fragment:uS,skinbase_vertex:dS,skinning_pars_vertex:fS,skinning_vertex:pS,skinnormal_vertex:mS,specularmap_fragment:gS,specularmap_pars_fragment:xS,tonemapping_fragment:vS,tonemapping_pars_fragment:yS,transmission_fragment:bS,transmission_pars_fragment:MS,uv_pars_fragment:SS,uv_pars_vertex:ES,uv_vertex:_S,worldpos_vertex:TS,background_vert:wS,background_frag:AS,backgroundCube_vert:RS,backgroundCube_frag:CS,cube_vert:PS,cube_frag:LS,depth_vert:IS,depth_frag:DS,distance_vert:BS,distance_frag:FS,equirect_vert:NS,equirect_frag:OS,linedashed_vert:US,linedashed_frag:HS,meshbasic_vert:zS,meshbasic_frag:kS,meshlambert_vert:GS,meshlambert_frag:VS,meshmatcap_vert:WS,meshmatcap_frag:XS,meshnormal_vert:YS,meshnormal_frag:KS,meshphong_vert:qS,meshphong_frag:ZS,meshphysical_vert:jS,meshphysical_frag:JS,meshtoon_vert:QS,meshtoon_frag:$S,points_vert:eE,points_frag:tE,shadow_vert:nE,shadow_frag:iE,sprite_vert:rE,sprite_frag:sE},Ee={common:{diffuse:{value:new re(16777215)},opacity:{value:1},map:{value:null},mapTransform:{value:new ot},alphaMap:{value:null},alphaMapTransform:{value:new ot},alphaTest:{value:0}},specularmap:{specularMap:{value:null},specularMapTransform:{value:new ot}},envmap:{envMap:{value:null},envMapRotation:{value:new ot},reflectivity:{value:1},ior:{value:1.5},refractionRatio:{value:.98},dfgLUT:{value:null}},aomap:{aoMap:{value:null},aoMapIntensity:{value:1},aoMapTransform:{value:new ot}},lightmap:{lightMap:{value:null},lightMapIntensity:{value:1},lightMapTransform:{value:new ot}},bumpmap:{bumpMap:{value:null},bumpMapTransform:{value:new ot},bumpScale:{value:1}},normalmap:{normalMap:{value:null},normalMapTransform:{value:new ot},normalScale:{value:new Y(1,1)}},displacementmap:{displacementMap:{value:null},displacementMapTransform:{value:new ot},displacementScale:{value:1},displacementBias:{value:0}},emissivemap:{emissiveMap:{value:null},emissiveMapTransform:{value:new ot}},metalnessmap:{metalnessMap:{value:null},metalnessMapTransform:{value:new ot}},roughnessmap:{roughnessMap:{value:null},roughnessMapTransform:{value:new ot}},gradientmap:{gradientMap:{value:null}},fog:{fogDensity:{value:25e-5},fogNear:{value:1},fogFar:{value:2e3},fogColor:{value:new re(16777215)}},lights:{ambientLightColor:{value:[]},lightProbe:{value:[]},directionalLights:{value:[],properties:{direction:{},color:{}}},directionalLightShadows:{value:[],properties:{shadowIntensity:1,shadowBias:{},shadowNormalBias:{},shadowRadius:{},shadowMapSize:{}}},directionalShadowMatrix:{value:[]},spotLights:{value:[],properties:{color:{},position:{},direction:{},distance:{},coneCos:{},penumbraCos:{},decay:{}}},spotLightShadows:{value:[],properties:{shadowIntensity:1,shadowBias:{},shadowNormalBias:{},shadowRadius:{},shadowMapSize:{}}},spotLightMap:{value:[]},spotLightMatrix:{value:[]},pointLights:{value:[],properties:{color:{},position:{},decay:{},distance:{}}},pointLightShadows:{value:[],properties:{shadowIntensity:1,shadowBias:{},shadowNormalBias:{},shadowRadius:{},shadowMapSize:{},shadowCameraNear:{},shadowCameraFar:{}}},pointShadowMatrix:{value:[]},hemisphereLights:{value:[],properties:{direction:{},skyColor:{},groundColor:{}}},rectAreaLights:{value:[],properties:{color:{},position:{},width:{},height:{}}},ltc_1:{value:null},ltc_2:{value:null},probesSH:{value:null},probesMin:{value:new _},probesMax:{value:new _},probesResolution:{value:new _}},points:{diffuse:{value:new re(16777215)},opacity:{value:1},size:{value:1},scale:{value:1},map:{value:null},alphaMap:{value:null},alphaMapTransform:{value:new ot},alphaTest:{value:0},uvTransform:{value:new ot}},sprite:{diffuse:{value:new re(16777215)},opacity:{value:1},center:{value:new Y(.5,.5)},rotation:{value:0},map:{value:null},mapTransform:{value:new ot},alphaMap:{value:null},alphaMapTransform:{value:new ot},alphaTest:{value:0}}},nr={basic:{uniforms:zn([Ee.common,Ee.specularmap,Ee.envmap,Ee.aomap,Ee.lightmap,Ee.fog]),vertexShader:ft.meshbasic_vert,fragmentShader:ft.meshbasic_frag},lambert:{uniforms:zn([Ee.common,Ee.specularmap,Ee.envmap,Ee.aomap,Ee.lightmap,Ee.emissivemap,Ee.bumpmap,Ee.normalmap,Ee.displacementmap,Ee.fog,Ee.lights,{emissive:{value:new re(0)},envMapIntensity:{value:1}}]),vertexShader:ft.meshlambert_vert,fragmentShader:ft.meshlambert_frag},phong:{uniforms:zn([Ee.common,Ee.specularmap,Ee.envmap,Ee.aomap,Ee.lightmap,Ee.emissivemap,Ee.bumpmap,Ee.normalmap,Ee.displacementmap,Ee.fog,Ee.lights,{emissive:{value:new re(0)},specular:{value:new re(1118481)},shininess:{value:30},envMapIntensity:{value:1}}]),vertexShader:ft.meshphong_vert,fragmentShader:ft.meshphong_frag},standard:{uniforms:zn([Ee.common,Ee.envmap,Ee.aomap,Ee.lightmap,Ee.emissivemap,Ee.bumpmap,Ee.normalmap,Ee.displacementmap,Ee.roughnessmap,Ee.metalnessmap,Ee.fog,Ee.lights,{emissive:{value:new re(0)},roughness:{value:1},metalness:{value:0},envMapIntensity:{value:1}}]),vertexShader:ft.meshphysical_vert,fragmentShader:ft.meshphysical_frag},toon:{uniforms:zn([Ee.common,Ee.aomap,Ee.lightmap,Ee.emissivemap,Ee.bumpmap,Ee.normalmap,Ee.displacementmap,Ee.gradientmap,Ee.fog,Ee.lights,{emissive:{value:new re(0)}}]),vertexShader:ft.meshtoon_vert,fragmentShader:ft.meshtoon_frag},matcap:{uniforms:zn([Ee.common,Ee.bumpmap,Ee.normalmap,Ee.displacementmap,Ee.fog,{matcap:{value:null}}]),vertexShader:ft.meshmatcap_vert,fragmentShader:ft.meshmatcap_frag},points:{uniforms:zn([Ee.points,Ee.fog]),vertexShader:ft.points_vert,fragmentShader:ft.points_frag},dashed:{uniforms:zn([Ee.common,Ee.fog,{scale:{value:1},dashSize:{value:1},totalSize:{value:2}}]),vertexShader:ft.linedashed_vert,fragmentShader:ft.linedashed_frag},depth:{uniforms:zn([Ee.common,Ee.displacementmap]),vertexShader:ft.depth_vert,fragmentShader:ft.depth_frag},normal:{uniforms:zn([Ee.common,Ee.bumpmap,Ee.normalmap,Ee.displacementmap,{opacity:{value:1}}]),vertexShader:ft.meshnormal_vert,fragmentShader:ft.meshnormal_frag},sprite:{uniforms:zn([Ee.sprite,Ee.fog]),vertexShader:ft.sprite_vert,fragmentShader:ft.sprite_frag},background:{uniforms:{uvTransform:{value:new ot},t2D:{value:null},backgroundIntensity:{value:1}},vertexShader:ft.background_vert,fragmentShader:ft.background_frag},backgroundCube:{uniforms:{envMap:{value:null},backgroundBlurriness:{value:0},backgroundIntensity:{value:1},backgroundRotation:{value:new ot}},vertexShader:ft.backgroundCube_vert,fragmentShader:ft.backgroundCube_frag},cube:{uniforms:{tCube:{value:null},tFlip:{value:-1},opacity:{value:1}},vertexShader:ft.cube_vert,fragmentShader:ft.cube_frag},equirect:{uniforms:{tEquirect:{value:null}},vertexShader:ft.equirect_vert,fragmentShader:ft.equirect_frag},distance:{uniforms:zn([Ee.common,Ee.displacementmap,{referencePosition:{value:new _},nearDistance:{value:1},farDistance:{value:1e3}}]),vertexShader:ft.distance_vert,fragmentShader:ft.distance_frag},shadow:{uniforms:zn([Ee.lights,Ee.fog,{color:{value:new re(0)},opacity:{value:1}}]),vertexShader:ft.shadow_vert,fragmentShader:ft.shadow_frag}};nr.physical={uniforms:zn([nr.standard.uniforms,{clearcoat:{value:0},clearcoatMap:{value:null},clearcoatMapTransform:{value:new ot},clearcoatNormalMap:{value:null},clearcoatNormalMapTransform:{value:new ot},clearcoatNormalScale:{value:new Y(1,1)},clearcoatRoughness:{value:0},clearcoatRoughnessMap:{value:null},clearcoatRoughnessMapTransform:{value:new ot},dispersion:{value:0},iridescence:{value:0},iridescenceMap:{value:null},iridescenceMapTransform:{value:new ot},iridescenceIOR:{value:1.3},iridescenceThicknessMinimum:{value:100},iridescenceThicknessMaximum:{value:400},iridescenceThicknessMap:{value:null},iridescenceThicknessMapTransform:{value:new ot},sheen:{value:0},sheenColor:{value:new re(0)},sheenColorMap:{value:null},sheenColorMapTransform:{value:new ot},sheenRoughness:{value:1},sheenRoughnessMap:{value:null},sheenRoughnessMapTransform:{value:new ot},transmission:{value:0},transmissionMap:{value:null},transmissionMapTransform:{value:new ot},transmissionSamplerSize:{value:new Y},transmissionSamplerMap:{value:null},thickness:{value:0},thicknessMap:{value:null},thicknessMapTransform:{value:new ot},attenuationDistance:{value:0},attenuationColor:{value:new re(0)},specularColor:{value:new re(1,1,1)},specularColorMap:{value:null},specularColorMapTransform:{value:new ot},specularIntensity:{value:1},specularIntensityMap:{value:null},specularIntensityMapTransform:{value:new ot},anisotropyVector:{value:new Y},anisotropyMap:{value:null},anisotropyMapTransform:{value:new ot}}]),vertexShader:ft.meshphysical_vert,fragmentShader:ft.meshphysical_frag};var gh={r:0,b:0,g:0},oE=new Ve,s0=new ot;s0.set(-1,0,0,0,1,0,0,0,1);function aE(i,e,t,n,r,s){let o=new re(0),a=r===!0?0:1,l,c,h=null,d=0,u=null;function f(y){let S=y.isScene===!0?y.background:null;if(S&&S.isTexture){let v=y.backgroundBlurriness>0;S=e.get(S,v)}return S}function p(y){let S=!1,v=f(y);v===null?g(o,a):v&&v.isColor&&(g(v,1),S=!0);let A=i.xr.getEnvironmentBlendMode();A==="additive"?t.buffers.color.setClear(0,0,0,1,s):A==="alpha-blend"&&t.buffers.color.setClear(0,0,0,0,s),(i.autoClear||S)&&(t.buffers.depth.setTest(!0),t.buffers.depth.setMask(!0),t.buffers.color.setMask(!0),i.clear(i.autoClearColor,i.autoClearDepth,i.autoClearStencil))}function x(y,S){let v=f(S);v&&(v.isCubeTexture||v.mapping===Aa)?(c===void 0&&(c=new Ae(new ri(1,1,1),new at({name:"BackgroundCubeMaterial",uniforms:Ss(nr.backgroundCube.uniforms),vertexShader:nr.backgroundCube.vertexShader,fragmentShader:nr.backgroundCube.fragmentShader,side:jn,depthTest:!1,depthWrite:!1,fog:!1,allowOverride:!1})),c.geometry.deleteAttribute("normal"),c.geometry.deleteAttribute("uv"),c.onBeforeRender=function(A,T,R){this.matrixWorld.copyPosition(R.matrixWorld)},Object.defineProperty(c.material,"envMap",{get:function(){return this.uniforms.envMap.value}}),n.update(c)),c.material.uniforms.envMap.value=v,c.material.uniforms.backgroundBlurriness.value=S.backgroundBlurriness,c.material.uniforms.backgroundIntensity.value=S.backgroundIntensity,c.material.uniforms.backgroundRotation.value.setFromMatrix4(oE.makeRotationFromEuler(S.backgroundRotation)).transpose(),v.isCubeTexture&&v.isRenderTargetTexture===!1&&c.material.uniforms.backgroundRotation.value.premultiply(s0),c.material.toneMapped=Mt.getTransfer(v.colorSpace)!==Lt,(h!==v||d!==v.version||u!==i.toneMapping)&&(c.material.needsUpdate=!0,h=v,d=v.version,u=i.toneMapping),c.layers.enableAll(),y.unshift(c,c.geometry,c.material,0,0,null)):v&&v.isTexture&&(l===void 0&&(l=new Ae(new Fe(2,2),new at({name:"BackgroundMaterial",uniforms:Ss(nr.background.uniforms),vertexShader:nr.background.vertexShader,fragmentShader:nr.background.fragmentShader,side:dr,depthTest:!1,depthWrite:!1,fog:!1,allowOverride:!1})),l.geometry.deleteAttribute("normal"),Object.defineProperty(l.material,"map",{get:function(){return this.uniforms.t2D.value}}),n.update(l)),l.material.uniforms.t2D.value=v,l.material.uniforms.backgroundIntensity.value=S.backgroundIntensity,l.material.toneMapped=Mt.getTransfer(v.colorSpace)!==Lt,v.matrixAutoUpdate===!0&&v.updateMatrix(),l.material.uniforms.uvTransform.value.copy(v.matrix),(h!==v||d!==v.version||u!==i.toneMapping)&&(l.material.needsUpdate=!0,h=v,d=v.version,u=i.toneMapping),l.layers.enableAll(),y.unshift(l,l.geometry,l.material,0,0,null))}function g(y,S){y.getRGB(gh,Ud(i)),t.buffers.color.setClear(gh.r,gh.g,gh.b,S,s)}function m(){c!==void 0&&(c.geometry.dispose(),c.material.dispose(),c=void 0),l!==void 0&&(l.geometry.dispose(),l.material.dispose(),l=void 0)}return{getClearColor:function(){return o},setClearColor:function(y,S=1){o.set(y),a=S,g(o,a)},getClearAlpha:function(){return a},setClearAlpha:function(y){a=y,g(o,a)},render:p,addToRenderList:x,dispose:m}}function lE(i,e){let t=i.getParameter(i.MAX_VERTEX_ATTRIBS),n={},r=u(null),s=r,o=!1;function a(L,O,D,U,F){let G=!1,k=d(L,U,D,O);s!==k&&(s=k,c(s.object)),G=f(L,U,D,F),G&&p(L,U,D,F),F!==null&&e.update(F,i.ELEMENT_ARRAY_BUFFER),(G||o)&&(o=!1,v(L,O,D,U),F!==null&&i.bindBuffer(i.ELEMENT_ARRAY_BUFFER,e.get(F).buffer))}function l(){return i.createVertexArray()}function c(L){return i.bindVertexArray(L)}function h(L){return i.deleteVertexArray(L)}function d(L,O,D,U){let F=U.wireframe===!0,G=n[O.id];G===void 0&&(G={},n[O.id]=G);let k=L.isInstancedMesh===!0?L.id:0,ee=G[k];ee===void 0&&(ee={},G[k]=ee);let K=ee[D.id];K===void 0&&(K={},ee[D.id]=K);let pe=K[F];return pe===void 0&&(pe=u(l()),K[F]=pe),pe}function u(L){let O=[],D=[],U=[];for(let F=0;F<t;F++)O[F]=0,D[F]=0,U[F]=0;return{geometry:null,program:null,wireframe:!1,newAttributes:O,enabledAttributes:D,attributeDivisors:U,object:L,attributes:{},index:null}}function f(L,O,D,U){let F=s.attributes,G=O.attributes,k=0,ee=D.getAttributes();for(let K in ee)if(ee[K].location>=0){let ue=F[K],Te=G[K];if(Te===void 0&&(K==="instanceMatrix"&&L.instanceMatrix&&(Te=L.instanceMatrix),K==="instanceColor"&&L.instanceColor&&(Te=L.instanceColor)),ue===void 0||ue.attribute!==Te||Te&&ue.data!==Te.data)return!0;k++}return s.attributesNum!==k||s.index!==U}function p(L,O,D,U){let F={},G=O.attributes,k=0,ee=D.getAttributes();for(let K in ee)if(ee[K].location>=0){let ue=G[K];ue===void 0&&(K==="instanceMatrix"&&L.instanceMatrix&&(ue=L.instanceMatrix),K==="instanceColor"&&L.instanceColor&&(ue=L.instanceColor));let Te={};Te.attribute=ue,ue&&ue.data&&(Te.data=ue.data),F[K]=Te,k++}s.attributes=F,s.attributesNum=k,s.index=U}function x(){let L=s.newAttributes;for(let O=0,D=L.length;O<D;O++)L[O]=0}function g(L){m(L,0)}function m(L,O){let D=s.newAttributes,U=s.enabledAttributes,F=s.attributeDivisors;D[L]=1,U[L]===0&&(i.enableVertexAttribArray(L),U[L]=1),F[L]!==O&&(i.vertexAttribDivisor(L,O),F[L]=O)}function y(){let L=s.newAttributes,O=s.enabledAttributes;for(let D=0,U=O.length;D<U;D++)O[D]!==L[D]&&(i.disableVertexAttribArray(D),O[D]=0)}function S(L,O,D,U,F,G,k){k===!0?i.vertexAttribIPointer(L,O,D,F,G):i.vertexAttribPointer(L,O,D,U,F,G)}function v(L,O,D,U){x();let F=U.attributes,G=D.getAttributes(),k=O.defaultAttributeValues;for(let ee in G){let K=G[ee];if(K.location>=0){let pe=F[ee];if(pe===void 0&&(ee==="instanceMatrix"&&L.instanceMatrix&&(pe=L.instanceMatrix),ee==="instanceColor"&&L.instanceColor&&(pe=L.instanceColor)),pe!==void 0){let ue=pe.normalized,Te=pe.itemSize,ht=e.get(pe);if(ht===void 0)continue;let Ft=ht.buffer,Ze=ht.type,J=ht.bytesPerElement,$=Ze===i.INT||Ze===i.UNSIGNED_INT||pe.gpuType===Lc;if(pe.isInterleavedBufferAttribute){let ie=pe.data,Be=ie.stride,je=pe.offset;if(ie.isInstancedInterleavedBuffer){for(let Oe=0;Oe<K.locationSize;Oe++)m(K.location+Oe,ie.meshPerAttribute);L.isInstancedMesh!==!0&&U._maxInstanceCount===void 0&&(U._maxInstanceCount=ie.meshPerAttribute*ie.count)}else for(let Oe=0;Oe<K.locationSize;Oe++)g(K.location+Oe);i.bindBuffer(i.ARRAY_BUFFER,Ft);for(let Oe=0;Oe<K.locationSize;Oe++)S(K.location+Oe,Te/K.locationSize,Ze,ue,Be*J,(je+Te/K.locationSize*Oe)*J,$)}else{if(pe.isInstancedBufferAttribute){for(let ie=0;ie<K.locationSize;ie++)m(K.location+ie,pe.meshPerAttribute);L.isInstancedMesh!==!0&&U._maxInstanceCount===void 0&&(U._maxInstanceCount=pe.meshPerAttribute*pe.count)}else for(let ie=0;ie<K.locationSize;ie++)g(K.location+ie);i.bindBuffer(i.ARRAY_BUFFER,Ft);for(let ie=0;ie<K.locationSize;ie++)S(K.location+ie,Te/K.locationSize,Ze,ue,Te*J,Te/K.locationSize*ie*J,$)}}else if(k!==void 0){let ue=k[ee];if(ue!==void 0)switch(ue.length){case 2:i.vertexAttrib2fv(K.location,ue);break;case 3:i.vertexAttrib3fv(K.location,ue);break;case 4:i.vertexAttrib4fv(K.location,ue);break;default:i.vertexAttrib1fv(K.location,ue)}}}}y()}function A(){w();for(let L in n){let O=n[L];for(let D in O){let U=O[D];for(let F in U){let G=U[F];for(let k in G)h(G[k].object),delete G[k];delete U[F]}}delete n[L]}}function T(L){if(n[L.id]===void 0)return;let O=n[L.id];for(let D in O){let U=O[D];for(let F in U){let G=U[F];for(let k in G)h(G[k].object),delete G[k];delete U[F]}}delete n[L.id]}function R(L){for(let O in n){let D=n[O];for(let U in D){let F=D[U];if(F[L.id]===void 0)continue;let G=F[L.id];for(let k in G)h(G[k].object),delete G[k];delete F[L.id]}}}function b(L){for(let O in n){let D=n[O],U=L.isInstancedMesh===!0?L.id:0,F=D[U];if(F!==void 0){for(let G in F){let k=F[G];for(let ee in k)h(k[ee].object),delete k[ee];delete F[G]}delete D[U],Object.keys(D).length===0&&delete n[O]}}}function w(){P(),o=!0,s!==r&&(s=r,c(s.object))}function P(){r.geometry=null,r.program=null,r.wireframe=!1}return{setup:a,reset:w,resetDefaultState:P,dispose:A,releaseStatesOfGeometry:T,releaseStatesOfObject:b,releaseStatesOfProgram:R,initAttributes:x,enableAttribute:g,disableUnusedAttributes:y}}function cE(i,e,t){let n;function r(l){n=l}function s(l,c){i.drawArrays(n,l,c),t.update(c,n,1)}function o(l,c,h){h!==0&&(i.drawArraysInstanced(n,l,c,h),t.update(c,n,h))}function a(l,c,h){if(h===0)return;e.get("WEBGL_multi_draw").multiDrawArraysWEBGL(n,l,0,c,0,h);let u=0;for(let f=0;f<h;f++)u+=c[f];t.update(u,n,1)}this.setMode=r,this.render=s,this.renderInstances=o,this.renderMultiDraw=a}function hE(i,e,t,n){let r;function s(){if(r!==void 0)return r;if(e.has("EXT_texture_filter_anisotropic")===!0){let R=e.get("EXT_texture_filter_anisotropic");r=i.getParameter(R.MAX_TEXTURE_MAX_ANISOTROPY_EXT)}else r=0;return r}function o(R){return!(R!==Ci&&n.convert(R)!==i.getParameter(i.IMPLEMENTATION_COLOR_READ_FORMAT))}function a(R){let b=R===Kt&&(e.has("EXT_color_buffer_half_float")||e.has("EXT_color_buffer_float"));return!(R!==Ln&&n.convert(R)!==i.getParameter(i.IMPLEMENTATION_COLOR_READ_TYPE)&&R!==Ri&&!b)}function l(R){if(R==="highp"){if(i.getShaderPrecisionFormat(i.VERTEX_SHADER,i.HIGH_FLOAT).precision>0&&i.getShaderPrecisionFormat(i.FRAGMENT_SHADER,i.HIGH_FLOAT).precision>0)return"highp";R="mediump"}return R==="mediump"&&i.getShaderPrecisionFormat(i.VERTEX_SHADER,i.MEDIUM_FLOAT).precision>0&&i.getShaderPrecisionFormat(i.FRAGMENT_SHADER,i.MEDIUM_FLOAT).precision>0?"mediump":"lowp"}let c=t.precision!==void 0?t.precision:"highp",h=l(c);h!==c&&(Xe("WebGLRenderer:",c,"not supported, using",h,"instead."),c=h);let d=t.logarithmicDepthBuffer===!0,u=t.reversedDepthBuffer===!0&&e.has("EXT_clip_control");t.reversedDepthBuffer===!0&&u===!1&&Xe("WebGLRenderer: Unable to use reversed depth buffer due to missing EXT_clip_control extension. Fallback to default depth buffer.");let f=i.getParameter(i.MAX_TEXTURE_IMAGE_UNITS),p=i.getParameter(i.MAX_VERTEX_TEXTURE_IMAGE_UNITS),x=i.getParameter(i.MAX_TEXTURE_SIZE),g=i.getParameter(i.MAX_CUBE_MAP_TEXTURE_SIZE),m=i.getParameter(i.MAX_VERTEX_ATTRIBS),y=i.getParameter(i.MAX_VERTEX_UNIFORM_VECTORS),S=i.getParameter(i.MAX_VARYING_VECTORS),v=i.getParameter(i.MAX_FRAGMENT_UNIFORM_VECTORS),A=i.getParameter(i.MAX_SAMPLES),T=i.getParameter(i.SAMPLES);return{isWebGL2:!0,getMaxAnisotropy:s,getMaxPrecision:l,textureFormatReadable:o,textureTypeReadable:a,precision:c,logarithmicDepthBuffer:d,reversedDepthBuffer:u,maxTextures:f,maxVertexTextures:p,maxTextureSize:x,maxCubemapSize:g,maxAttributes:m,maxVertexUniforms:y,maxVaryings:S,maxFragmentUniforms:v,maxSamples:A,samples:T}}function uE(i){let e=this,t=null,n=0,r=!1,s=!1,o=new Rn,a=new ot,l={value:null,needsUpdate:!1};this.uniform=l,this.numPlanes=0,this.numIntersection=0,this.init=function(d,u){let f=d.length!==0||u||n!==0||r;return r=u,n=d.length,f},this.beginShadows=function(){s=!0,h(null)},this.endShadows=function(){s=!1},this.setGlobalState=function(d,u){t=h(d,u,0)},this.setState=function(d,u,f){let p=d.clippingPlanes,x=d.clipIntersection,g=d.clipShadows,m=i.get(d);if(!r||p===null||p.length===0||s&&!g)s?h(null):c();else{let y=s?0:n,S=y*4,v=m.clippingState||null;l.value=v,v=h(p,u,S,f);for(let A=0;A!==S;++A)v[A]=t[A];m.clippingState=v,this.numIntersection=x?this.numPlanes:0,this.numPlanes+=y}};function c(){l.value!==t&&(l.value=t,l.needsUpdate=n>0),e.numPlanes=n,e.numIntersection=0}function h(d,u,f,p){let x=d!==null?d.length:0,g=null;if(x!==0){if(g=l.value,p!==!0||g===null){let m=f+x*4,y=u.matrixWorldInverse;a.getNormalMatrix(y),(g===null||g.length<m)&&(g=new Float32Array(m));for(let S=0,v=f;S!==x;++S,v+=4)o.copy(d[S]).applyMatrix4(y,a),o.normal.toArray(g,v),g[v+3]=o.constant}l.value=g,l.needsUpdate=!0}return e.numPlanes=x,e.numIntersection=0,g}}var qr=4,Nm=[.125,.215,.35,.446,.526,.582],Es=20,dE=256,Fa=new si,Om=new re,Gd=null,Vd=0,Wd=0,Xd=!1,fE=new _,vh=class{constructor(e){this._renderer=e,this._pingPongRenderTarget=null,this._lodMax=0,this._cubeSize=0,this._sizeLods=[],this._sigmas=[],this._lodMeshes=[],this._backgroundBox=null,this._cubemapMaterial=null,this._equirectMaterial=null,this._blurMaterial=null,this._ggxMaterial=null}fromScene(e,t=0,n=.1,r=100,s={}){let{size:o=256,position:a=fE}=s;Gd=this._renderer.getRenderTarget(),Vd=this._renderer.getActiveCubeFace(),Wd=this._renderer.getActiveMipmapLevel(),Xd=this._renderer.xr.enabled,this._renderer.xr.enabled=!1,this._setSize(o);let l=this._allocateTargets();return l.depthBuffer=!0,this._sceneToCubeUV(e,n,r,l,a),t>0&&this._blur(l,0,0,t),this._applyPMREM(l),this._cleanup(l),l}fromEquirectangular(e,t=null){return this._fromTexture(e,t)}fromCubemap(e,t=null){return this._fromTexture(e,t)}compileCubemapShader(){this._cubemapMaterial===null&&(this._cubemapMaterial=zm(),this._compileMaterial(this._cubemapMaterial))}compileEquirectangularShader(){this._equirectMaterial===null&&(this._equirectMaterial=Hm(),this._compileMaterial(this._equirectMaterial))}dispose(){this._dispose(),this._cubemapMaterial!==null&&this._cubemapMaterial.dispose(),this._equirectMaterial!==null&&this._equirectMaterial.dispose(),this._backgroundBox!==null&&(this._backgroundBox.geometry.dispose(),this._backgroundBox.material.dispose())}_setSize(e){this._lodMax=Math.floor(Math.log2(e)),this._cubeSize=Math.pow(2,this._lodMax)}_dispose(){this._blurMaterial!==null&&this._blurMaterial.dispose(),this._ggxMaterial!==null&&this._ggxMaterial.dispose(),this._pingPongRenderTarget!==null&&this._pingPongRenderTarget.dispose();for(let e=0;e<this._lodMeshes.length;e++)this._lodMeshes[e].geometry.dispose()}_cleanup(e){this._renderer.setRenderTarget(Gd,Vd,Wd),this._renderer.xr.enabled=Xd,e.scissorTest=!1,mo(e,0,0,e.width,e.height)}_fromTexture(e,t){e.mapping===Xr||e.mapping===bs?this._setSize(e.image.length===0?16:e.image[0].width||e.image[0].image.width):this._setSize(e.image.width/4),Gd=this._renderer.getRenderTarget(),Vd=this._renderer.getActiveCubeFace(),Wd=this._renderer.getActiveMipmapLevel(),Xd=this._renderer.xr.enabled,this._renderer.xr.enabled=!1;let n=t||this._allocateTargets();return this._textureToCubeUV(e,n),this._applyPMREM(n),this._cleanup(n),n}_allocateTargets(){let e=3*Math.max(this._cubeSize,112),t=4*this._cubeSize,n={magFilter:xn,minFilter:xn,generateMipmaps:!1,type:Kt,format:Ci,colorSpace:ea,depthBuffer:!1},r=Um(e,t,n);if(this._pingPongRenderTarget===null||this._pingPongRenderTarget.width!==e||this._pingPongRenderTarget.height!==t){this._pingPongRenderTarget!==null&&this._dispose(),this._pingPongRenderTarget=Um(e,t,n);let{_lodMax:s}=this;({lodMeshes:this._lodMeshes,sizeLods:this._sizeLods,sigmas:this._sigmas}=pE(s)),this._blurMaterial=gE(s,e,t),this._ggxMaterial=mE(s,e,t)}return r}_compileMaterial(e){let t=new Ae(new Dt,e);this._renderer.compile(t,Fa)}_sceneToCubeUV(e,t,n,r,s){let l=new Hn(90,1,t,n),c=[1,-1,1,1,1,1],h=[1,1,1,-1,-1,-1],d=this._renderer,u=d.autoClear,f=d.toneMapping;d.getClearColor(Om),d.toneMapping=Gi,d.autoClear=!1,d.state.buffers.depth.getReversed()&&(d.setRenderTarget(r),d.clearDepth(),d.setRenderTarget(null)),this._backgroundBox===null&&(this._backgroundBox=new Ae(new ri,new Ct({name:"PMREM.Background",side:jn,depthWrite:!1,depthTest:!1})));let x=this._backgroundBox,g=x.material,m=!1,y=e.background;y?y.isColor&&(g.color.copy(y),e.background=null,m=!0):(g.color.copy(Om),m=!0);for(let S=0;S<6;S++){let v=S%3;v===0?(l.up.set(0,c[S],0),l.position.set(s.x,s.y,s.z),l.lookAt(s.x+h[S],s.y,s.z)):v===1?(l.up.set(0,0,c[S]),l.position.set(s.x,s.y,s.z),l.lookAt(s.x,s.y+h[S],s.z)):(l.up.set(0,c[S],0),l.position.set(s.x,s.y,s.z),l.lookAt(s.x,s.y,s.z+h[S]));let A=this._cubeSize;mo(r,v*A,S>2?A:0,A,A),d.setRenderTarget(r),m&&d.render(x,l),d.render(e,l)}d.toneMapping=f,d.autoClear=u,e.background=y}_textureToCubeUV(e,t){let n=this._renderer,r=e.mapping===Xr||e.mapping===bs;r?(this._cubemapMaterial===null&&(this._cubemapMaterial=zm()),this._cubemapMaterial.uniforms.flipEnvMap.value=e.isRenderTargetTexture===!1?-1:1):this._equirectMaterial===null&&(this._equirectMaterial=Hm());let s=r?this._cubemapMaterial:this._equirectMaterial,o=this._lodMeshes[0];o.material=s;let a=s.uniforms;a.envMap.value=e;let l=this._cubeSize;mo(t,0,0,3*l,2*l),n.setRenderTarget(t),n.render(o,Fa)}_applyPMREM(e){let t=this._renderer,n=t.autoClear;t.autoClear=!1;let r=this._lodMeshes.length;for(let s=1;s<r;s++)this._applyGGXFilter(e,s-1,s);t.autoClear=n}_applyGGXFilter(e,t,n){let r=this._renderer,s=this._pingPongRenderTarget,o=this._ggxMaterial,a=this._lodMeshes[n];a.material=o;let l=o.uniforms,c=n/(this._lodMeshes.length-1),h=t/(this._lodMeshes.length-1),d=Math.sqrt(c*c-h*h),u=0+c*1.25,f=d*u,{_lodMax:p}=this,x=this._sizeLods[n],g=3*x*(n>p-qr?n-p+qr:0),m=4*(this._cubeSize-x);l.envMap.value=e.texture,l.roughness.value=f,l.mipInt.value=p-t,mo(s,g,m,3*x,2*x),r.setRenderTarget(s),r.render(a,Fa),l.envMap.value=s.texture,l.roughness.value=0,l.mipInt.value=p-n,mo(e,g,m,3*x,2*x),r.setRenderTarget(e),r.render(a,Fa)}_blur(e,t,n,r,s){let o=this._pingPongRenderTarget;this._halfBlur(e,o,t,n,r,"latitudinal",s),this._halfBlur(o,e,n,n,r,"longitudinal",s)}_halfBlur(e,t,n,r,s,o,a){let l=this._renderer,c=this._blurMaterial;o!=="latitudinal"&&o!=="longitudinal"&&et("blur direction must be either latitudinal or longitudinal!");let h=3,d=this._lodMeshes[r];d.material=c;let u=c.uniforms,f=this._sizeLods[n]-1,p=isFinite(s)?Math.PI/(2*f):2*Math.PI/(2*Es-1),x=s/p,g=isFinite(s)?1+Math.floor(h*x):Es;g>Es&&Xe(`sigmaRadians, ${s}, is too large and will clip, as it requested ${g} samples when the maximum is set to ${Es}`);let m=[],y=0;for(let R=0;R<Es;++R){let b=R/x,w=Math.exp(-b*b/2);m.push(w),R===0?y+=w:R<g&&(y+=2*w)}for(let R=0;R<m.length;R++)m[R]=m[R]/y;u.envMap.value=e.texture,u.samples.value=g,u.weights.value=m,u.latitudinal.value=o==="latitudinal",a&&(u.poleAxis.value=a);let{_lodMax:S}=this;u.dTheta.value=p,u.mipInt.value=S-n;let v=this._sizeLods[r],A=3*v*(r>S-qr?r-S+qr:0),T=4*(this._cubeSize-v);mo(t,A,T,3*v,2*v),l.setRenderTarget(t),l.render(d,Fa)}};function pE(i){let e=[],t=[],n=[],r=i,s=i-qr+1+Nm.length;for(let o=0;o<s;o++){let a=Math.pow(2,r);e.push(a);let l=1/a;o>i-qr?l=Nm[o-i+qr-1]:o===0&&(l=0),t.push(l);let c=1/(a-2),h=-c,d=1+c,u=[h,h,d,h,d,d,h,h,d,d,h,d],f=6,p=6,x=3,g=2,m=1,y=new Float32Array(x*p*f),S=new Float32Array(g*p*f),v=new Float32Array(m*p*f);for(let T=0;T<f;T++){let R=T%3*2/3-1,b=T>2?0:-1,w=[R,b,0,R+2/3,b,0,R+2/3,b+1,0,R,b,0,R+2/3,b+1,0,R,b+1,0];y.set(w,x*p*T),S.set(u,g*p*T);let P=[T,T,T,T,T,T];v.set(P,m*p*T)}let A=new Dt;A.setAttribute("position",new nn(y,x)),A.setAttribute("uv",new nn(S,g)),A.setAttribute("faceIndex",new nn(v,m)),n.push(new Ae(A,null)),r>qr&&r--}return{lodMeshes:n,sizeLods:e,sigmas:t}}function Um(i,e,t){let n=new Nt(i,e,t);return n.texture.mapping=Aa,n.texture.name="PMREM.cubeUv",n.scissorTest=!0,n}function mo(i,e,t,n,r){i.viewport.set(e,t,n,r),i.scissor.set(e,t,n,r)}function mE(i,e,t){return new at({name:"PMREMGGXConvolution",defines:{GGX_SAMPLES:dE,CUBEUV_TEXEL_WIDTH:1/e,CUBEUV_TEXEL_HEIGHT:1/t,CUBEUV_MAX_MIP:`${i}.0`},uniforms:{envMap:{value:null},roughness:{value:0},mipInt:{value:0}},vertexShader:Mh(),fragmentShader:`

			precision highp float;
			precision highp int;

			varying vec3 vOutputDirection;

			uniform sampler2D envMap;
			uniform float roughness;
			uniform float mipInt;

			#define ENVMAP_TYPE_CUBE_UV
			#include <cube_uv_reflection_fragment>

			#define PI 3.14159265359

			// Van der Corput radical inverse
			float radicalInverse_VdC(uint bits) {
				bits = (bits << 16u) | (bits >> 16u);
				bits = ((bits & 0x55555555u) << 1u) | ((bits & 0xAAAAAAAAu) >> 1u);
				bits = ((bits & 0x33333333u) << 2u) | ((bits & 0xCCCCCCCCu) >> 2u);
				bits = ((bits & 0x0F0F0F0Fu) << 4u) | ((bits & 0xF0F0F0F0u) >> 4u);
				bits = ((bits & 0x00FF00FFu) << 8u) | ((bits & 0xFF00FF00u) >> 8u);
				return float(bits) * 2.3283064365386963e-10; // / 0x100000000
			}

			// Hammersley sequence
			vec2 hammersley(uint i, uint N) {
				return vec2(float(i) / float(N), radicalInverse_VdC(i));
			}

			// GGX VNDF importance sampling (Eric Heitz 2018)
			// "Sampling the GGX Distribution of Visible Normals"
			// https://jcgt.org/published/0007/04/01/
			vec3 importanceSampleGGX_VNDF(vec2 Xi, vec3 V, float roughness) {
				float alpha = roughness * roughness;

				// Section 4.1: Orthonormal basis
				vec3 T1 = vec3(1.0, 0.0, 0.0);
				vec3 T2 = cross(V, T1);

				// Section 4.2: Parameterization of projected area
				float r = sqrt(Xi.x);
				float phi = 2.0 * PI * Xi.y;
				float t1 = r * cos(phi);
				float t2 = r * sin(phi);
				float s = 0.5 * (1.0 + V.z);
				t2 = (1.0 - s) * sqrt(1.0 - t1 * t1) + s * t2;

				// Section 4.3: Reprojection onto hemisphere
				vec3 Nh = t1 * T1 + t2 * T2 + sqrt(max(0.0, 1.0 - t1 * t1 - t2 * t2)) * V;

				// Section 3.4: Transform back to ellipsoid configuration
				return normalize(vec3(alpha * Nh.x, alpha * Nh.y, max(0.0, Nh.z)));
			}

			void main() {
				vec3 N = normalize(vOutputDirection);
				vec3 V = N; // Assume view direction equals normal for pre-filtering

				vec3 prefilteredColor = vec3(0.0);
				float totalWeight = 0.0;

				// For very low roughness, just sample the environment directly
				if (roughness < 0.001) {
					gl_FragColor = vec4(bilinearCubeUV(envMap, N, mipInt), 1.0);
					return;
				}

				// Tangent space basis for VNDF sampling
				vec3 up = abs(N.z) < 0.999 ? vec3(0.0, 0.0, 1.0) : vec3(1.0, 0.0, 0.0);
				vec3 tangent = normalize(cross(up, N));
				vec3 bitangent = cross(N, tangent);

				for(uint i = 0u; i < uint(GGX_SAMPLES); i++) {
					vec2 Xi = hammersley(i, uint(GGX_SAMPLES));

					// For PMREM, V = N, so in tangent space V is always (0, 0, 1)
					vec3 H_tangent = importanceSampleGGX_VNDF(Xi, vec3(0.0, 0.0, 1.0), roughness);

					// Transform H back to world space
					vec3 H = normalize(tangent * H_tangent.x + bitangent * H_tangent.y + N * H_tangent.z);
					vec3 L = normalize(2.0 * dot(V, H) * H - V);

					float NdotL = max(dot(N, L), 0.0);

					if(NdotL > 0.0) {
						// Sample environment at fixed mip level
						// VNDF importance sampling handles the distribution filtering
						vec3 sampleColor = bilinearCubeUV(envMap, L, mipInt);

						// Weight by NdotL for the split-sum approximation
						// VNDF PDF naturally accounts for the visible microfacet distribution
						prefilteredColor += sampleColor * NdotL;
						totalWeight += NdotL;
					}
				}

				if (totalWeight > 0.0) {
					prefilteredColor = prefilteredColor / totalWeight;
				}

				gl_FragColor = vec4(prefilteredColor, 1.0);
			}
		`,blending:Ai,depthTest:!1,depthWrite:!1})}function gE(i,e,t){let n=new Float32Array(Es),r=new _(0,1,0);return new at({name:"SphericalGaussianBlur",defines:{n:Es,CUBEUV_TEXEL_WIDTH:1/e,CUBEUV_TEXEL_HEIGHT:1/t,CUBEUV_MAX_MIP:`${i}.0`},uniforms:{envMap:{value:null},samples:{value:1},weights:{value:n},latitudinal:{value:!1},dTheta:{value:0},mipInt:{value:0},poleAxis:{value:r}},vertexShader:Mh(),fragmentShader:`

			precision mediump float;
			precision mediump int;

			varying vec3 vOutputDirection;

			uniform sampler2D envMap;
			uniform int samples;
			uniform float weights[ n ];
			uniform bool latitudinal;
			uniform float dTheta;
			uniform float mipInt;
			uniform vec3 poleAxis;

			#define ENVMAP_TYPE_CUBE_UV
			#include <cube_uv_reflection_fragment>

			vec3 getSample( float theta, vec3 axis ) {

				float cosTheta = cos( theta );
				// Rodrigues' axis-angle rotation
				vec3 sampleDirection = vOutputDirection * cosTheta
					+ cross( axis, vOutputDirection ) * sin( theta )
					+ axis * dot( axis, vOutputDirection ) * ( 1.0 - cosTheta );

				return bilinearCubeUV( envMap, sampleDirection, mipInt );

			}

			void main() {

				vec3 axis = latitudinal ? poleAxis : cross( poleAxis, vOutputDirection );

				if ( all( equal( axis, vec3( 0.0 ) ) ) ) {

					axis = vec3( vOutputDirection.z, 0.0, - vOutputDirection.x );

				}

				axis = normalize( axis );

				gl_FragColor = vec4( 0.0, 0.0, 0.0, 1.0 );
				gl_FragColor.rgb += weights[ 0 ] * getSample( 0.0, axis );

				for ( int i = 1; i < n; i++ ) {

					if ( i >= samples ) {

						break;

					}

					float theta = dTheta * float( i );
					gl_FragColor.rgb += weights[ i ] * getSample( -1.0 * theta, axis );
					gl_FragColor.rgb += weights[ i ] * getSample( theta, axis );

				}

			}
		`,blending:Ai,depthTest:!1,depthWrite:!1})}function Hm(){return new at({name:"EquirectangularToCubeUV",uniforms:{envMap:{value:null}},vertexShader:Mh(),fragmentShader:`

			precision mediump float;
			precision mediump int;

			varying vec3 vOutputDirection;

			uniform sampler2D envMap;

			#include <common>

			void main() {

				vec3 outputDirection = normalize( vOutputDirection );
				vec2 uv = equirectUv( outputDirection );

				gl_FragColor = vec4( texture2D ( envMap, uv ).rgb, 1.0 );

			}
		`,blending:Ai,depthTest:!1,depthWrite:!1})}function zm(){return new at({name:"CubemapToCubeUV",uniforms:{envMap:{value:null},flipEnvMap:{value:-1}},vertexShader:Mh(),fragmentShader:`

			precision mediump float;
			precision mediump int;

			uniform float flipEnvMap;

			varying vec3 vOutputDirection;

			uniform samplerCube envMap;

			void main() {

				gl_FragColor = textureCube( envMap, vec3( flipEnvMap * vOutputDirection.x, vOutputDirection.yz ) );

			}
		`,blending:Ai,depthTest:!1,depthWrite:!1})}function Mh(){return`

		precision mediump float;
		precision mediump int;

		attribute float faceIndex;

		varying vec3 vOutputDirection;

		// RH coordinate system; PMREM face-indexing convention
		vec3 getDirection( vec2 uv, float face ) {

			uv = 2.0 * uv - 1.0;

			vec3 direction = vec3( uv, 1.0 );

			if ( face == 0.0 ) {

				direction = direction.zyx; // ( 1, v, u ) pos x

			} else if ( face == 1.0 ) {

				direction = direction.xzy;
				direction.xz *= -1.0; // ( -u, 1, -v ) pos y

			} else if ( face == 2.0 ) {

				direction.x *= -1.0; // ( -u, v, 1 ) pos z

			} else if ( face == 3.0 ) {

				direction = direction.zyx;
				direction.xz *= -1.0; // ( -1, v, -u ) neg x

			} else if ( face == 4.0 ) {

				direction = direction.xzy;
				direction.xy *= -1.0; // ( -u, -1, v ) neg y

			} else if ( face == 5.0 ) {

				direction.z *= -1.0; // ( u, v, -1 ) neg z

			}

			return direction;

		}

		void main() {

			vOutputDirection = getDirection( uv, faceIndex );
			gl_Position = vec4( position, 1.0 );

		}
	`}var yh=class extends Nt{constructor(e=1,t={}){super(e,e,t),this.isWebGLCubeRenderTarget=!0;let n={width:e,height:e,depth:1},r=[n,n,n,n,n,n];this.texture=new aa(r),this._setTextureOptions(t),this.texture.isRenderTargetTexture=!0}fromEquirectangularTexture(e,t){this.texture.type=t.type,this.texture.colorSpace=t.colorSpace,this.texture.generateMipmaps=t.generateMipmaps,this.texture.minFilter=t.minFilter,this.texture.magFilter=t.magFilter;let n={uniforms:{tEquirect:{value:null}},vertexShader:`

				varying vec3 vWorldDirection;

				vec3 transformDirection( in vec3 dir, in mat4 matrix ) {

					return normalize( ( matrix * vec4( dir, 0.0 ) ).xyz );

				}

				void main() {

					vWorldDirection = transformDirection( position, modelMatrix );

					#include <begin_vertex>
					#include <project_vertex>

				}
			`,fragmentShader:`

				uniform sampler2D tEquirect;

				varying vec3 vWorldDirection;

				#include <common>

				void main() {

					vec3 direction = normalize( vWorldDirection );

					vec2 sampleUV = equirectUv( direction );

					gl_FragColor = texture2D( tEquirect, sampleUV );

				}
			`},r=new ri(5,5,5),s=new at({name:"CubemapFromEquirect",uniforms:Ss(n.uniforms),vertexShader:n.vertexShader,fragmentShader:n.fragmentShader,side:jn,blending:Ai});s.uniforms.tEquirect.value=t;let o=new Ae(r,s),a=t.minFilter;return t.minFilter===er&&(t.minFilter=xn),new wc(1,10,this).update(e,o),t.minFilter=a,o.geometry.dispose(),o.material.dispose(),this}clear(e,t=!0,n=!0,r=!0){let s=e.getRenderTarget();for(let o=0;o<6;o++)e.setRenderTarget(this,o),e.clear(t,n,r);e.setRenderTarget(s)}};function xE(i){let e=new WeakMap,t=new WeakMap,n=null;function r(u,f=!1){return u==null?null:f?o(u):s(u)}function s(u){if(u&&u.isTexture){let f=u.mapping;if(f===Rc||f===Cc)if(e.has(u)){let p=e.get(u).texture;return a(p,u.mapping)}else{let p=u.image;if(p&&p.height>0){let x=new yh(p.height);return x.fromEquirectangularTexture(i,u),e.set(u,x),u.addEventListener("dispose",c),a(x.texture,u.mapping)}else return null}}return u}function o(u){if(u&&u.isTexture){let f=u.mapping,p=f===Rc||f===Cc,x=f===Xr||f===bs;if(p||x){let g=t.get(u),m=g!==void 0?g.texture.pmremVersion:0;if(u.isRenderTargetTexture&&u.pmremVersion!==m)return n===null&&(n=new vh(i)),g=p?n.fromEquirectangular(u,g):n.fromCubemap(u,g),g.texture.pmremVersion=u.pmremVersion,t.set(u,g),g.texture;if(g!==void 0)return g.texture;{let y=u.image;return p&&y&&y.height>0||x&&y&&l(y)?(n===null&&(n=new vh(i)),g=p?n.fromEquirectangular(u):n.fromCubemap(u),g.texture.pmremVersion=u.pmremVersion,t.set(u,g),u.addEventListener("dispose",h),g.texture):null}}}return u}function a(u,f){return f===Rc?u.mapping=Xr:f===Cc&&(u.mapping=bs),u}function l(u){let f=0,p=6;for(let x=0;x<p;x++)u[x]!==void 0&&f++;return f===p}function c(u){let f=u.target;f.removeEventListener("dispose",c);let p=e.get(f);p!==void 0&&(e.delete(f),p.dispose())}function h(u){let f=u.target;f.removeEventListener("dispose",h);let p=t.get(f);p!==void 0&&(t.delete(f),p.dispose())}function d(){e=new WeakMap,t=new WeakMap,n!==null&&(n.dispose(),n=null)}return{get:r,dispose:d}}function vE(i){let e={};function t(n){if(e[n]!==void 0)return e[n];let r=i.getExtension(n);return e[n]=r,r}return{has:function(n){return t(n)!==null},init:function(){t("EXT_color_buffer_float"),t("WEBGL_clip_cull_distance"),t("OES_texture_float_linear"),t("EXT_color_buffer_half_float"),t("WEBGL_multisampled_render_to_texture"),t("WEBGL_render_shared_exponent")},get:function(n){let r=t(n);return r===null&&us("WebGLRenderer: "+n+" extension not supported."),r}}}function yE(i,e,t,n){let r={},s=new WeakMap;function o(d){let u=d.target;u.index!==null&&e.remove(u.index);for(let p in u.attributes)e.remove(u.attributes[p]);u.removeEventListener("dispose",o),delete r[u.id];let f=s.get(u);f&&(e.remove(f),s.delete(u)),n.releaseStatesOfGeometry(u),u.isInstancedBufferGeometry===!0&&delete u._maxInstanceCount,t.memory.geometries--}function a(d,u){return r[u.id]===!0||(u.addEventListener("dispose",o),r[u.id]=!0,t.memory.geometries++),u}function l(d){let u=d.attributes;for(let f in u)e.update(u[f],i.ARRAY_BUFFER)}function c(d){let u=[],f=d.index,p=d.attributes.position,x=0;if(p===void 0)return;if(f!==null){let y=f.array;x=f.version;for(let S=0,v=y.length;S<v;S+=3){let A=y[S+0],T=y[S+1],R=y[S+2];u.push(A,T,T,R,R,A)}}else{let y=p.array;x=p.version;for(let S=0,v=y.length/3-1;S<v;S+=3){let A=S+0,T=S+1,R=S+2;u.push(A,T,T,R,R,A)}}let g=new(p.count>=65535?oa:sa)(u,1);g.version=x;let m=s.get(d);m&&e.remove(m),s.set(d,g)}function h(d){let u=s.get(d);if(u){let f=d.index;f!==null&&u.version<f.version&&c(d)}else c(d);return s.get(d)}return{get:a,update:l,getWireframeAttribute:h}}function bE(i,e,t){let n;function r(d){n=d}let s,o;function a(d){s=d.type,o=d.bytesPerElement}function l(d,u){i.drawElements(n,u,s,d*o),t.update(u,n,1)}function c(d,u,f){f!==0&&(i.drawElementsInstanced(n,u,s,d*o,f),t.update(u,n,f))}function h(d,u,f){if(f===0)return;e.get("WEBGL_multi_draw").multiDrawElementsWEBGL(n,u,0,s,d,0,f);let x=0;for(let g=0;g<f;g++)x+=u[g];t.update(x,n,1)}this.setMode=r,this.setIndex=a,this.render=l,this.renderInstances=c,this.renderMultiDraw=h}function ME(i){let e={geometries:0,textures:0},t={frame:0,calls:0,triangles:0,points:0,lines:0};function n(s,o,a){switch(t.calls++,o){case i.TRIANGLES:t.triangles+=a*(s/3);break;case i.LINES:t.lines+=a*(s/2);break;case i.LINE_STRIP:t.lines+=a*(s-1);break;case i.LINE_LOOP:t.lines+=a*s;break;case i.POINTS:t.points+=a*s;break;default:et("WebGLInfo: Unknown draw mode:",o);break}}function r(){t.calls=0,t.triangles=0,t.points=0,t.lines=0}return{memory:e,render:t,programs:null,autoReset:!0,reset:r,update:n}}function SE(i,e,t){let n=new WeakMap,r=new qe;function s(o,a,l){let c=o.morphTargetInfluences,h=a.morphAttributes.position||a.morphAttributes.normal||a.morphAttributes.color,d=h!==void 0?h.length:0,u=n.get(a);if(u===void 0||u.count!==d){let w=function(){R.dispose(),n.delete(a),a.removeEventListener("dispose",w)};u!==void 0&&u.texture.dispose();let f=a.morphAttributes.position!==void 0,p=a.morphAttributes.normal!==void 0,x=a.morphAttributes.color!==void 0,g=a.morphAttributes.position||[],m=a.morphAttributes.normal||[],y=a.morphAttributes.color||[],S=0;f===!0&&(S=1),p===!0&&(S=2),x===!0&&(S=3);let v=a.attributes.position.count*S,A=1;v>e.maxTextureSize&&(A=Math.ceil(v/e.maxTextureSize),v=e.maxTextureSize);let T=new Float32Array(v*A*4*d),R=new ia(T,v,A,d);R.type=Ri,R.needsUpdate=!0;let b=S*4;for(let P=0;P<d;P++){let L=g[P],O=m[P],D=y[P],U=v*A*4*P;for(let F=0;F<L.count;F++){let G=F*b;f===!0&&(r.fromBufferAttribute(L,F),T[U+G+0]=r.x,T[U+G+1]=r.y,T[U+G+2]=r.z,T[U+G+3]=0),p===!0&&(r.fromBufferAttribute(O,F),T[U+G+4]=r.x,T[U+G+5]=r.y,T[U+G+6]=r.z,T[U+G+7]=0),x===!0&&(r.fromBufferAttribute(D,F),T[U+G+8]=r.x,T[U+G+9]=r.y,T[U+G+10]=r.z,T[U+G+11]=D.itemSize===4?r.w:1)}}u={count:d,texture:R,size:new Y(v,A)},n.set(a,u),a.addEventListener("dispose",w)}if(o.isInstancedMesh===!0&&o.morphTexture!==null)l.getUniforms().setValue(i,"morphTexture",o.morphTexture,t);else{let f=0;for(let x=0;x<c.length;x++)f+=c[x];let p=a.morphTargetsRelative?1:1-f;l.getUniforms().setValue(i,"morphTargetBaseInfluence",p),l.getUniforms().setValue(i,"morphTargetInfluences",c)}l.getUniforms().setValue(i,"morphTargetsTexture",u.texture,t),l.getUniforms().setValue(i,"morphTargetsTextureSize",u.size)}return{update:s}}function EE(i,e,t,n,r){let s=new WeakMap;function o(c){let h=r.render.frame,d=c.geometry,u=e.get(c,d);if(s.get(u)!==h&&(e.update(u),s.set(u,h)),c.isInstancedMesh&&(c.hasEventListener("dispose",l)===!1&&c.addEventListener("dispose",l),s.get(c)!==h&&(t.update(c.instanceMatrix,i.ARRAY_BUFFER),c.instanceColor!==null&&t.update(c.instanceColor,i.ARRAY_BUFFER),s.set(c,h))),c.isSkinnedMesh){let f=c.skeleton;s.get(f)!==h&&(f.update(),s.set(f,h))}return u}function a(){s=new WeakMap}function l(c){let h=c.target;h.removeEventListener("dispose",l),n.releaseStatesOfObject(h),t.remove(h.instanceMatrix),h.instanceColor!==null&&t.remove(h.instanceColor)}return{update:o,dispose:a}}var _E={[bd]:"LINEAR_TONE_MAPPING",[Md]:"REINHARD_TONE_MAPPING",[Sd]:"CINEON_TONE_MAPPING",[Ed]:"ACES_FILMIC_TONE_MAPPING",[Td]:"AGX_TONE_MAPPING",[ys]:"NEUTRAL_TONE_MAPPING",[_d]:"CUSTOM_TONE_MAPPING"};function TE(i,e,t,n,r,s){let o=new Nt(e,t,{type:i,depthBuffer:r,stencilBuffer:s,samples:n?4:0,depthTexture:r?new ki(e,t):void 0}),a=new Nt(e,t,{type:Kt,depthBuffer:!1,stencilBuffer:!1}),l=new Dt;l.setAttribute("position",new tt([-1,3,0,-1,-1,0,3,-1,0],3)),l.setAttribute("uv",new tt([0,2,0,0,2,0],2));let c=new fc({uniforms:{tDiffuse:{value:null}},vertexShader:`
			precision highp float;

			uniform mat4 modelViewMatrix;
			uniform mat4 projectionMatrix;

			attribute vec3 position;
			attribute vec2 uv;

			varying vec2 vUv;

			void main() {
				vUv = uv;
				gl_Position = projectionMatrix * modelViewMatrix * vec4( position, 1.0 );
			}`,fragmentShader:`
			precision highp float;

			uniform sampler2D tDiffuse;

			varying vec2 vUv;

			#include <tonemapping_pars_fragment>
			#include <colorspace_pars_fragment>

			void main() {
				gl_FragColor = texture2D( tDiffuse, vUv );

				#ifdef LINEAR_TONE_MAPPING
					gl_FragColor.rgb = LinearToneMapping( gl_FragColor.rgb );
				#elif defined( REINHARD_TONE_MAPPING )
					gl_FragColor.rgb = ReinhardToneMapping( gl_FragColor.rgb );
				#elif defined( CINEON_TONE_MAPPING )
					gl_FragColor.rgb = CineonToneMapping( gl_FragColor.rgb );
				#elif defined( ACES_FILMIC_TONE_MAPPING )
					gl_FragColor.rgb = ACESFilmicToneMapping( gl_FragColor.rgb );
				#elif defined( AGX_TONE_MAPPING )
					gl_FragColor.rgb = AgXToneMapping( gl_FragColor.rgb );
				#elif defined( NEUTRAL_TONE_MAPPING )
					gl_FragColor.rgb = NeutralToneMapping( gl_FragColor.rgb );
				#elif defined( CUSTOM_TONE_MAPPING )
					gl_FragColor.rgb = CustomToneMapping( gl_FragColor.rgb );
				#endif

				#ifdef SRGB_TRANSFER
					gl_FragColor = sRGBTransferOETF( gl_FragColor );
				#endif
			}`,depthTest:!1,depthWrite:!1}),h=new Ae(l,c),d=new si(-1,1,1,-1,0,1),u=null,f=null,p=!1,x,g=null,m=[],y=!1;this.setSize=function(S,v){o.setSize(S,v),a.setSize(S,v);for(let A=0;A<m.length;A++){let T=m[A];T.setSize&&T.setSize(S,v)}},this.setEffects=function(S){m=S,y=m.length>0&&m[0].isRenderPass===!0;let v=o.width,A=o.height;for(let T=0;T<m.length;T++){let R=m[T];R.setSize&&R.setSize(v,A)}},this.begin=function(S,v){if(p||S.toneMapping===Gi&&m.length===0)return!1;if(g=v,v!==null){let A=v.width,T=v.height;(o.width!==A||o.height!==T)&&this.setSize(A,T)}return y===!1&&S.setRenderTarget(o),x=S.toneMapping,S.toneMapping=Gi,!0},this.hasRenderPass=function(){return y},this.end=function(S,v){S.toneMapping=x,p=!0;let A=o,T=a;for(let R=0;R<m.length;R++){let b=m[R];if(b.enabled!==!1&&(b.render(S,T,A,v),b.needsSwap!==!1)){let w=A;A=T,T=w}}if(u!==S.outputColorSpace||f!==S.toneMapping){u=S.outputColorSpace,f=S.toneMapping,c.defines={},Mt.getTransfer(u)===Lt&&(c.defines.SRGB_TRANSFER="");let R=_E[f];R&&(c.defines[R]=""),c.needsUpdate=!0}c.uniforms.tDiffuse.value=A.texture,S.setRenderTarget(g),S.render(h,d),g=null,p=!1},this.isCompositing=function(){return p},this.dispose=function(){o.depthTexture&&o.depthTexture.dispose(),o.dispose(),a.dispose(),l.dispose(),c.dispose()}}var o0=new Tn,qd=new ki(1,1),a0=new ia,l0=new tc,c0=new aa,km=[],Gm=[],Vm=new Float32Array(16),Wm=new Float32Array(9),Xm=new Float32Array(4);function xo(i,e,t){let n=i[0];if(n<=0||n>0)return i;let r=e*t,s=km[r];if(s===void 0&&(s=new Float32Array(r),km[r]=s),e!==0){n.toArray(s,0);for(let o=1,a=0;o!==e;++o)a+=t,i[o].toArray(s,a)}return s}function vn(i,e){if(i.length!==e.length)return!1;for(let t=0,n=i.length;t<n;t++)if(i[t]!==e[t])return!1;return!0}function yn(i,e){for(let t=0,n=e.length;t<n;t++)i[t]=e[t]}function Sh(i,e){let t=Gm[e];t===void 0&&(t=new Int32Array(e),Gm[e]=t);for(let n=0;n!==e;++n)t[n]=i.allocateTextureUnit();return t}function wE(i,e){let t=this.cache;t[0]!==e&&(i.uniform1f(this.addr,e),t[0]=e)}function AE(i,e){let t=this.cache;if(e.x!==void 0)(t[0]!==e.x||t[1]!==e.y)&&(i.uniform2f(this.addr,e.x,e.y),t[0]=e.x,t[1]=e.y);else{if(vn(t,e))return;i.uniform2fv(this.addr,e),yn(t,e)}}function RE(i,e){let t=this.cache;if(e.x!==void 0)(t[0]!==e.x||t[1]!==e.y||t[2]!==e.z)&&(i.uniform3f(this.addr,e.x,e.y,e.z),t[0]=e.x,t[1]=e.y,t[2]=e.z);else if(e.r!==void 0)(t[0]!==e.r||t[1]!==e.g||t[2]!==e.b)&&(i.uniform3f(this.addr,e.r,e.g,e.b),t[0]=e.r,t[1]=e.g,t[2]=e.b);else{if(vn(t,e))return;i.uniform3fv(this.addr,e),yn(t,e)}}function CE(i,e){let t=this.cache;if(e.x!==void 0)(t[0]!==e.x||t[1]!==e.y||t[2]!==e.z||t[3]!==e.w)&&(i.uniform4f(this.addr,e.x,e.y,e.z,e.w),t[0]=e.x,t[1]=e.y,t[2]=e.z,t[3]=e.w);else{if(vn(t,e))return;i.uniform4fv(this.addr,e),yn(t,e)}}function PE(i,e){let t=this.cache,n=e.elements;if(n===void 0){if(vn(t,e))return;i.uniformMatrix2fv(this.addr,!1,e),yn(t,e)}else{if(vn(t,n))return;Xm.set(n),i.uniformMatrix2fv(this.addr,!1,Xm),yn(t,n)}}function LE(i,e){let t=this.cache,n=e.elements;if(n===void 0){if(vn(t,e))return;i.uniformMatrix3fv(this.addr,!1,e),yn(t,e)}else{if(vn(t,n))return;Wm.set(n),i.uniformMatrix3fv(this.addr,!1,Wm),yn(t,n)}}function IE(i,e){let t=this.cache,n=e.elements;if(n===void 0){if(vn(t,e))return;i.uniformMatrix4fv(this.addr,!1,e),yn(t,e)}else{if(vn(t,n))return;Vm.set(n),i.uniformMatrix4fv(this.addr,!1,Vm),yn(t,n)}}function DE(i,e){let t=this.cache;t[0]!==e&&(i.uniform1i(this.addr,e),t[0]=e)}function BE(i,e){let t=this.cache;if(e.x!==void 0)(t[0]!==e.x||t[1]!==e.y)&&(i.uniform2i(this.addr,e.x,e.y),t[0]=e.x,t[1]=e.y);else{if(vn(t,e))return;i.uniform2iv(this.addr,e),yn(t,e)}}function FE(i,e){let t=this.cache;if(e.x!==void 0)(t[0]!==e.x||t[1]!==e.y||t[2]!==e.z)&&(i.uniform3i(this.addr,e.x,e.y,e.z),t[0]=e.x,t[1]=e.y,t[2]=e.z);else{if(vn(t,e))return;i.uniform3iv(this.addr,e),yn(t,e)}}function NE(i,e){let t=this.cache;if(e.x!==void 0)(t[0]!==e.x||t[1]!==e.y||t[2]!==e.z||t[3]!==e.w)&&(i.uniform4i(this.addr,e.x,e.y,e.z,e.w),t[0]=e.x,t[1]=e.y,t[2]=e.z,t[3]=e.w);else{if(vn(t,e))return;i.uniform4iv(this.addr,e),yn(t,e)}}function OE(i,e){let t=this.cache;t[0]!==e&&(i.uniform1ui(this.addr,e),t[0]=e)}function UE(i,e){let t=this.cache;if(e.x!==void 0)(t[0]!==e.x||t[1]!==e.y)&&(i.uniform2ui(this.addr,e.x,e.y),t[0]=e.x,t[1]=e.y);else{if(vn(t,e))return;i.uniform2uiv(this.addr,e),yn(t,e)}}function HE(i,e){let t=this.cache;if(e.x!==void 0)(t[0]!==e.x||t[1]!==e.y||t[2]!==e.z)&&(i.uniform3ui(this.addr,e.x,e.y,e.z),t[0]=e.x,t[1]=e.y,t[2]=e.z);else{if(vn(t,e))return;i.uniform3uiv(this.addr,e),yn(t,e)}}function zE(i,e){let t=this.cache;if(e.x!==void 0)(t[0]!==e.x||t[1]!==e.y||t[2]!==e.z||t[3]!==e.w)&&(i.uniform4ui(this.addr,e.x,e.y,e.z,e.w),t[0]=e.x,t[1]=e.y,t[2]=e.z,t[3]=e.w);else{if(vn(t,e))return;i.uniform4uiv(this.addr,e),yn(t,e)}}function kE(i,e,t){let n=this.cache,r=t.allocateTextureUnit();n[0]!==r&&(i.uniform1i(this.addr,r),n[0]=r);let s;this.type===i.SAMPLER_2D_SHADOW?(qd.compareFunction=t.isReversedDepthBuffer()?mh:ph,s=qd):s=o0,t.setTexture2D(e||s,r)}function GE(i,e,t){let n=this.cache,r=t.allocateTextureUnit();n[0]!==r&&(i.uniform1i(this.addr,r),n[0]=r),t.setTexture3D(e||l0,r)}function VE(i,e,t){let n=this.cache,r=t.allocateTextureUnit();n[0]!==r&&(i.uniform1i(this.addr,r),n[0]=r),t.setTextureCube(e||c0,r)}function WE(i,e,t){let n=this.cache,r=t.allocateTextureUnit();n[0]!==r&&(i.uniform1i(this.addr,r),n[0]=r),t.setTexture2DArray(e||a0,r)}function XE(i){switch(i){case 5126:return wE;case 35664:return AE;case 35665:return RE;case 35666:return CE;case 35674:return PE;case 35675:return LE;case 35676:return IE;case 5124:case 35670:return DE;case 35667:case 35671:return BE;case 35668:case 35672:return FE;case 35669:case 35673:return NE;case 5125:return OE;case 36294:return UE;case 36295:return HE;case 36296:return zE;case 35678:case 36198:case 36298:case 36306:case 35682:return kE;case 35679:case 36299:case 36307:return GE;case 35680:case 36300:case 36308:case 36293:return VE;case 36289:case 36303:case 36311:case 36292:return WE}}function YE(i,e){i.uniform1fv(this.addr,e)}function KE(i,e){let t=xo(e,this.size,2);i.uniform2fv(this.addr,t)}function qE(i,e){let t=xo(e,this.size,3);i.uniform3fv(this.addr,t)}function ZE(i,e){let t=xo(e,this.size,4);i.uniform4fv(this.addr,t)}function jE(i,e){let t=xo(e,this.size,4);i.uniformMatrix2fv(this.addr,!1,t)}function JE(i,e){let t=xo(e,this.size,9);i.uniformMatrix3fv(this.addr,!1,t)}function QE(i,e){let t=xo(e,this.size,16);i.uniformMatrix4fv(this.addr,!1,t)}function $E(i,e){i.uniform1iv(this.addr,e)}function e_(i,e){i.uniform2iv(this.addr,e)}function t_(i,e){i.uniform3iv(this.addr,e)}function n_(i,e){i.uniform4iv(this.addr,e)}function i_(i,e){i.uniform1uiv(this.addr,e)}function r_(i,e){i.uniform2uiv(this.addr,e)}function s_(i,e){i.uniform3uiv(this.addr,e)}function o_(i,e){i.uniform4uiv(this.addr,e)}function a_(i,e,t){let n=this.cache,r=e.length,s=Sh(t,r);vn(n,s)||(i.uniform1iv(this.addr,s),yn(n,s));let o;this.type===i.SAMPLER_2D_SHADOW?o=qd:o=o0;for(let a=0;a!==r;++a)t.setTexture2D(e[a]||o,s[a])}function l_(i,e,t){let n=this.cache,r=e.length,s=Sh(t,r);vn(n,s)||(i.uniform1iv(this.addr,s),yn(n,s));for(let o=0;o!==r;++o)t.setTexture3D(e[o]||l0,s[o])}function c_(i,e,t){let n=this.cache,r=e.length,s=Sh(t,r);vn(n,s)||(i.uniform1iv(this.addr,s),yn(n,s));for(let o=0;o!==r;++o)t.setTextureCube(e[o]||c0,s[o])}function h_(i,e,t){let n=this.cache,r=e.length,s=Sh(t,r);vn(n,s)||(i.uniform1iv(this.addr,s),yn(n,s));for(let o=0;o!==r;++o)t.setTexture2DArray(e[o]||a0,s[o])}function u_(i){switch(i){case 5126:return YE;case 35664:return KE;case 35665:return qE;case 35666:return ZE;case 35674:return jE;case 35675:return JE;case 35676:return QE;case 5124:case 35670:return $E;case 35667:case 35671:return e_;case 35668:case 35672:return t_;case 35669:case 35673:return n_;case 5125:return i_;case 36294:return r_;case 36295:return s_;case 36296:return o_;case 35678:case 36198:case 36298:case 36306:case 35682:return a_;case 35679:case 36299:case 36307:return l_;case 35680:case 36300:case 36308:case 36293:return c_;case 36289:case 36303:case 36311:case 36292:return h_}}var Zd=class{constructor(e,t,n){this.id=e,this.addr=n,this.cache=[],this.type=t.type,this.setValue=XE(t.type)}},jd=class{constructor(e,t,n){this.id=e,this.addr=n,this.cache=[],this.type=t.type,this.size=t.size,this.setValue=u_(t.type)}},Jd=class{constructor(e){this.id=e,this.seq=[],this.map={}}setValue(e,t,n){let r=this.seq;for(let s=0,o=r.length;s!==o;++s){let a=r[s];a.setValue(e,t[a.id],n)}}},Yd=/(\w+)(\])?(\[|\.)?/g;function Ym(i,e){i.seq.push(e),i.map[e.id]=e}function d_(i,e,t){let n=i.name,r=n.length;for(Yd.lastIndex=0;;){let s=Yd.exec(n),o=Yd.lastIndex,a=s[1],l=s[2]==="]",c=s[3];if(l&&(a=a|0),c===void 0||c==="["&&o+2===r){Ym(t,c===void 0?new Zd(a,i,e):new jd(a,i,e));break}else{let d=t.map[a];d===void 0&&(d=new Jd(a),Ym(t,d)),t=d}}}var go=class{constructor(e,t){this.seq=[],this.map={};let n=e.getProgramParameter(t,e.ACTIVE_UNIFORMS);for(let o=0;o<n;++o){let a=e.getActiveUniform(t,o),l=e.getUniformLocation(t,a.name);d_(a,l,this)}let r=[],s=[];for(let o of this.seq)o.type===e.SAMPLER_2D_SHADOW||o.type===e.SAMPLER_CUBE_SHADOW||o.type===e.SAMPLER_2D_ARRAY_SHADOW?r.push(o):s.push(o);r.length>0&&(this.seq=r.concat(s))}setValue(e,t,n,r){let s=this.map[t];s!==void 0&&s.setValue(e,n,r)}setOptional(e,t,n){let r=t[n];r!==void 0&&this.setValue(e,n,r)}static upload(e,t,n,r){for(let s=0,o=t.length;s!==o;++s){let a=t[s],l=n[a.id];l.needsUpdate!==!1&&a.setValue(e,l.value,r)}}static seqWithValue(e,t){let n=[];for(let r=0,s=e.length;r!==s;++r){let o=e[r];o.id in t&&n.push(o)}return n}};function Km(i,e,t){let n=i.createShader(e);return i.shaderSource(n,t),i.compileShader(n),n}var f_=37297,p_=0;function m_(i,e){let t=i.split(`
`),n=[],r=Math.max(e-6,0),s=Math.min(e+6,t.length);for(let o=r;o<s;o++){let a=o+1;n.push(`${a===e?">":" "} ${a}: ${t[o]}`)}return n.join(`
`)}var qm=new ot;function g_(i){Mt._getMatrix(qm,Mt.workingColorSpace,i);let e=`mat3( ${qm.elements.map(t=>t.toFixed(4))} )`;switch(Mt.getTransfer(i)){case ta:return[e,"LinearTransferOETF"];case Lt:return[e,"sRGBTransferOETF"];default:return Xe("WebGLProgram: Unsupported color space: ",i),[e,"LinearTransferOETF"]}}function Zm(i,e,t){let n=i.getShaderParameter(e,i.COMPILE_STATUS),s=(i.getShaderInfoLog(e)||"").trim();if(n&&s==="")return"";let o=/ERROR: 0:(\d+)/.exec(s);if(o){let a=parseInt(o[1]);return t.toUpperCase()+`

`+s+`

`+m_(i.getShaderSource(e),a)}else return s}function x_(i,e){let t=g_(e);return[`vec4 ${i}( vec4 value ) {`,`	return ${t[1]}( vec4( value.rgb * ${t[0]}, value.a ) );`,"}"].join(`
`)}var v_={[bd]:"Linear",[Md]:"Reinhard",[Sd]:"Cineon",[Ed]:"ACESFilmic",[Td]:"AgX",[ys]:"Neutral",[_d]:"Custom"};function y_(i,e){let t=v_[e];return t===void 0?(Xe("WebGLProgram: Unsupported toneMapping:",e),"vec3 "+i+"( vec3 color ) { return LinearToneMapping( color ); }"):"vec3 "+i+"( vec3 color ) { return "+t+"ToneMapping( color ); }"}var xh=new _;function b_(){Mt.getLuminanceCoefficients(xh);let i=xh.x.toFixed(4),e=xh.y.toFixed(4),t=xh.z.toFixed(4);return["float luminance( const in vec3 rgb ) {",`	const vec3 weights = vec3( ${i}, ${e}, ${t} );`,"	return dot( weights, rgb );","}"].join(`
`)}function M_(i){return[i.extensionClipCullDistance?"#extension GL_ANGLE_clip_cull_distance : require":"",i.extensionMultiDraw?"#extension GL_ANGLE_multi_draw : require":""].filter(Oa).join(`
`)}function S_(i){let e=[];for(let t in i){let n=i[t];n!==!1&&e.push("#define "+t+" "+n)}return e.join(`
`)}function E_(i,e){let t={},n=i.getProgramParameter(e,i.ACTIVE_ATTRIBUTES);for(let r=0;r<n;r++){let s=i.getActiveAttrib(e,r),o=s.name,a=1;s.type===i.FLOAT_MAT2&&(a=2),s.type===i.FLOAT_MAT3&&(a=3),s.type===i.FLOAT_MAT4&&(a=4),t[o]={type:s.type,location:i.getAttribLocation(e,o),locationSize:a}}return t}function Oa(i){return i!==""}function jm(i,e){let t=e.numSpotLightShadows+e.numSpotLightMaps-e.numSpotLightShadowsWithMaps;return i.replace(/NUM_DIR_LIGHTS/g,e.numDirLights).replace(/NUM_SPOT_LIGHTS/g,e.numSpotLights).replace(/NUM_SPOT_LIGHT_MAPS/g,e.numSpotLightMaps).replace(/NUM_SPOT_LIGHT_COORDS/g,t).replace(/NUM_RECT_AREA_LIGHTS/g,e.numRectAreaLights).replace(/NUM_POINT_LIGHTS/g,e.numPointLights).replace(/NUM_HEMI_LIGHTS/g,e.numHemiLights).replace(/NUM_DIR_LIGHT_SHADOWS/g,e.numDirLightShadows).replace(/NUM_SPOT_LIGHT_SHADOWS_WITH_MAPS/g,e.numSpotLightShadowsWithMaps).replace(/NUM_SPOT_LIGHT_SHADOWS/g,e.numSpotLightShadows).replace(/NUM_POINT_LIGHT_SHADOWS/g,e.numPointLightShadows)}function Jm(i,e){return i.replace(/NUM_CLIPPING_PLANES/g,e.numClippingPlanes).replace(/UNION_CLIPPING_PLANES/g,e.numClippingPlanes-e.numClipIntersection)}var __=/^[ \t]*#include +<([\w\d./]+)>/gm;function Qd(i){return i.replace(__,w_)}var T_=new Map;function w_(i,e){let t=ft[e];if(t===void 0){let n=T_.get(e);if(n!==void 0)t=ft[n],Xe('WebGLRenderer: Shader chunk "%s" has been deprecated. Use "%s" instead.',e,n);else throw new Error("THREE.WebGLProgram: Can not resolve #include <"+e+">")}return Qd(t)}var A_=/#pragma unroll_loop_start\s+for\s*\(\s*int\s+i\s*=\s*(\d+)\s*;\s*i\s*<\s*(\d+)\s*;\s*i\s*\+\+\s*\)\s*{([\s\S]+?)}\s+#pragma unroll_loop_end/g;function Qm(i){return i.replace(A_,R_)}function R_(i,e,t,n){let r="";for(let s=parseInt(e);s<parseInt(t);s++)r+=n.replace(/\[\s*i\s*\]/g,"[ "+s+" ]").replace(/UNROLLED_LOOP_INDEX/g,s);return r}function $m(i){let e=`precision ${i.precision} float;
	precision ${i.precision} int;
	precision ${i.precision} sampler2D;
	precision ${i.precision} samplerCube;
	precision ${i.precision} sampler3D;
	precision ${i.precision} sampler2DArray;
	precision ${i.precision} sampler2DShadow;
	precision ${i.precision} samplerCubeShadow;
	precision ${i.precision} sampler2DArrayShadow;
	precision ${i.precision} isampler2D;
	precision ${i.precision} isampler3D;
	precision ${i.precision} isamplerCube;
	precision ${i.precision} isampler2DArray;
	precision ${i.precision} usampler2D;
	precision ${i.precision} usampler3D;
	precision ${i.precision} usamplerCube;
	precision ${i.precision} usampler2DArray;
	`;return i.precision==="highp"?e+=`
#define HIGH_PRECISION`:i.precision==="mediump"?e+=`
#define MEDIUM_PRECISION`:i.precision==="lowp"&&(e+=`
#define LOW_PRECISION`),e}var C_={[vs]:"SHADOWMAP_TYPE_PCF",[ho]:"SHADOWMAP_TYPE_VSM"};function P_(i){return C_[i.shadowMapType]||"SHADOWMAP_TYPE_BASIC"}var L_={[Xr]:"ENVMAP_TYPE_CUBE",[bs]:"ENVMAP_TYPE_CUBE",[Aa]:"ENVMAP_TYPE_CUBE_UV"};function I_(i){return i.envMap===!1?"ENVMAP_TYPE_CUBE":L_[i.envMapMode]||"ENVMAP_TYPE_CUBE"}var D_={[bs]:"ENVMAP_MODE_REFRACTION"};function B_(i){return i.envMap===!1?"ENVMAP_MODE_REFLECTION":D_[i.envMapMode]||"ENVMAP_MODE_REFLECTION"}var F_={[yd]:"ENVMAP_BLENDING_MULTIPLY",[mm]:"ENVMAP_BLENDING_MIX",[gm]:"ENVMAP_BLENDING_ADD"};function N_(i){return i.envMap===!1?"ENVMAP_BLENDING_NONE":F_[i.combine]||"ENVMAP_BLENDING_NONE"}function O_(i){let e=i.envMapCubeUVHeight;if(e===null)return null;let t=Math.log2(e)-2,n=1/e;return{texelWidth:1/(3*Math.max(Math.pow(2,t),112)),texelHeight:n,maxMip:t}}function U_(i,e,t,n){let r=i.getContext(),s=t.defines,o=t.vertexShader,a=t.fragmentShader,l=P_(t),c=I_(t),h=B_(t),d=N_(t),u=O_(t),f=M_(t),p=S_(s),x=r.createProgram(),g,m,y=t.glslVersion?"#version "+t.glslVersion+`
`:"";t.isRawShaderMaterial?(g=["#define SHADER_TYPE "+t.shaderType,"#define SHADER_NAME "+t.shaderName,p].filter(Oa).join(`
`),g.length>0&&(g+=`
`),m=["#define SHADER_TYPE "+t.shaderType,"#define SHADER_NAME "+t.shaderName,p].filter(Oa).join(`
`),m.length>0&&(m+=`
`)):(g=[$m(t),"#define SHADER_TYPE "+t.shaderType,"#define SHADER_NAME "+t.shaderName,p,t.extensionClipCullDistance?"#define USE_CLIP_DISTANCE":"",t.batching?"#define USE_BATCHING":"",t.batchingColor?"#define USE_BATCHING_COLOR":"",t.instancing?"#define USE_INSTANCING":"",t.instancingColor?"#define USE_INSTANCING_COLOR":"",t.instancingMorph?"#define USE_INSTANCING_MORPH":"",t.useFog&&t.fog?"#define USE_FOG":"",t.useFog&&t.fogExp2?"#define FOG_EXP2":"",t.map?"#define USE_MAP":"",t.envMap?"#define USE_ENVMAP":"",t.envMap?"#define "+h:"",t.lightMap?"#define USE_LIGHTMAP":"",t.aoMap?"#define USE_AOMAP":"",t.bumpMap?"#define USE_BUMPMAP":"",t.normalMap?"#define USE_NORMALMAP":"",t.normalMapObjectSpace?"#define USE_NORMALMAP_OBJECTSPACE":"",t.normalMapTangentSpace?"#define USE_NORMALMAP_TANGENTSPACE":"",t.displacementMap?"#define USE_DISPLACEMENTMAP":"",t.emissiveMap?"#define USE_EMISSIVEMAP":"",t.anisotropy?"#define USE_ANISOTROPY":"",t.anisotropyMap?"#define USE_ANISOTROPYMAP":"",t.clearcoatMap?"#define USE_CLEARCOATMAP":"",t.clearcoatRoughnessMap?"#define USE_CLEARCOAT_ROUGHNESSMAP":"",t.clearcoatNormalMap?"#define USE_CLEARCOAT_NORMALMAP":"",t.iridescenceMap?"#define USE_IRIDESCENCEMAP":"",t.iridescenceThicknessMap?"#define USE_IRIDESCENCE_THICKNESSMAP":"",t.specularMap?"#define USE_SPECULARMAP":"",t.specularColorMap?"#define USE_SPECULAR_COLORMAP":"",t.specularIntensityMap?"#define USE_SPECULAR_INTENSITYMAP":"",t.roughnessMap?"#define USE_ROUGHNESSMAP":"",t.metalnessMap?"#define USE_METALNESSMAP":"",t.alphaMap?"#define USE_ALPHAMAP":"",t.alphaHash?"#define USE_ALPHAHASH":"",t.transmission?"#define USE_TRANSMISSION":"",t.transmissionMap?"#define USE_TRANSMISSIONMAP":"",t.thicknessMap?"#define USE_THICKNESSMAP":"",t.sheenColorMap?"#define USE_SHEEN_COLORMAP":"",t.sheenRoughnessMap?"#define USE_SHEEN_ROUGHNESSMAP":"",t.mapUv?"#define MAP_UV "+t.mapUv:"",t.alphaMapUv?"#define ALPHAMAP_UV "+t.alphaMapUv:"",t.lightMapUv?"#define LIGHTMAP_UV "+t.lightMapUv:"",t.aoMapUv?"#define AOMAP_UV "+t.aoMapUv:"",t.emissiveMapUv?"#define EMISSIVEMAP_UV "+t.emissiveMapUv:"",t.bumpMapUv?"#define BUMPMAP_UV "+t.bumpMapUv:"",t.normalMapUv?"#define NORMALMAP_UV "+t.normalMapUv:"",t.displacementMapUv?"#define DISPLACEMENTMAP_UV "+t.displacementMapUv:"",t.metalnessMapUv?"#define METALNESSMAP_UV "+t.metalnessMapUv:"",t.roughnessMapUv?"#define ROUGHNESSMAP_UV "+t.roughnessMapUv:"",t.anisotropyMapUv?"#define ANISOTROPYMAP_UV "+t.anisotropyMapUv:"",t.clearcoatMapUv?"#define CLEARCOATMAP_UV "+t.clearcoatMapUv:"",t.clearcoatNormalMapUv?"#define CLEARCOAT_NORMALMAP_UV "+t.clearcoatNormalMapUv:"",t.clearcoatRoughnessMapUv?"#define CLEARCOAT_ROUGHNESSMAP_UV "+t.clearcoatRoughnessMapUv:"",t.iridescenceMapUv?"#define IRIDESCENCEMAP_UV "+t.iridescenceMapUv:"",t.iridescenceThicknessMapUv?"#define IRIDESCENCE_THICKNESSMAP_UV "+t.iridescenceThicknessMapUv:"",t.sheenColorMapUv?"#define SHEEN_COLORMAP_UV "+t.sheenColorMapUv:"",t.sheenRoughnessMapUv?"#define SHEEN_ROUGHNESSMAP_UV "+t.sheenRoughnessMapUv:"",t.specularMapUv?"#define SPECULARMAP_UV "+t.specularMapUv:"",t.specularColorMapUv?"#define SPECULAR_COLORMAP_UV "+t.specularColorMapUv:"",t.specularIntensityMapUv?"#define SPECULAR_INTENSITYMAP_UV "+t.specularIntensityMapUv:"",t.transmissionMapUv?"#define TRANSMISSIONMAP_UV "+t.transmissionMapUv:"",t.thicknessMapUv?"#define THICKNESSMAP_UV "+t.thicknessMapUv:"",t.vertexTangents&&t.flatShading===!1?"#define USE_TANGENT":"",t.vertexNormals?"#define HAS_NORMAL":"",t.vertexColors?"#define USE_COLOR":"",t.vertexAlphas?"#define USE_COLOR_ALPHA":"",t.vertexUv1s?"#define USE_UV1":"",t.vertexUv2s?"#define USE_UV2":"",t.vertexUv3s?"#define USE_UV3":"",t.pointsUvs?"#define USE_POINTS_UV":"",t.flatShading?"#define FLAT_SHADED":"",t.skinning?"#define USE_SKINNING":"",t.morphTargets?"#define USE_MORPHTARGETS":"",t.morphNormals&&t.flatShading===!1?"#define USE_MORPHNORMALS":"",t.morphColors?"#define USE_MORPHCOLORS":"",t.morphTargetsCount>0?"#define MORPHTARGETS_TEXTURE_STRIDE "+t.morphTextureStride:"",t.morphTargetsCount>0?"#define MORPHTARGETS_COUNT "+t.morphTargetsCount:"",t.doubleSided?"#define DOUBLE_SIDED":"",t.flipSided?"#define FLIP_SIDED":"",t.shadowMapEnabled?"#define USE_SHADOWMAP":"",t.shadowMapEnabled?"#define "+l:"",t.sizeAttenuation?"#define USE_SIZEATTENUATION":"",t.numLightProbes>0?"#define USE_LIGHT_PROBES":"",t.logarithmicDepthBuffer?"#define USE_LOGARITHMIC_DEPTH_BUFFER":"",t.reversedDepthBuffer?"#define USE_REVERSED_DEPTH_BUFFER":"","uniform mat4 modelMatrix;","uniform mat4 modelViewMatrix;","uniform mat4 projectionMatrix;","uniform mat4 viewMatrix;","uniform mat3 normalMatrix;","uniform vec3 cameraPosition;","uniform bool isOrthographic;","#ifdef USE_INSTANCING","	attribute mat4 instanceMatrix;","#endif","#ifdef USE_INSTANCING_COLOR","	attribute vec3 instanceColor;","#endif","#ifdef USE_INSTANCING_MORPH","	uniform sampler2D morphTexture;","#endif","attribute vec3 position;","attribute vec3 normal;","attribute vec2 uv;","#ifdef USE_UV1","	attribute vec2 uv1;","#endif","#ifdef USE_UV2","	attribute vec2 uv2;","#endif","#ifdef USE_UV3","	attribute vec2 uv3;","#endif","#ifdef USE_TANGENT","	attribute vec4 tangent;","#endif","#if defined( USE_COLOR_ALPHA )","	attribute vec4 color;","#elif defined( USE_COLOR )","	attribute vec3 color;","#endif","#ifdef USE_SKINNING","	attribute vec4 skinIndex;","	attribute vec4 skinWeight;","#endif",`
`].filter(Oa).join(`
`),m=[$m(t),"#define SHADER_TYPE "+t.shaderType,"#define SHADER_NAME "+t.shaderName,p,t.useFog&&t.fog?"#define USE_FOG":"",t.useFog&&t.fogExp2?"#define FOG_EXP2":"",t.alphaToCoverage?"#define ALPHA_TO_COVERAGE":"",t.map?"#define USE_MAP":"",t.matcap?"#define USE_MATCAP":"",t.envMap?"#define USE_ENVMAP":"",t.envMap?"#define "+c:"",t.envMap?"#define "+h:"",t.envMap?"#define "+d:"",u?"#define CUBEUV_TEXEL_WIDTH "+u.texelWidth:"",u?"#define CUBEUV_TEXEL_HEIGHT "+u.texelHeight:"",u?"#define CUBEUV_MAX_MIP "+u.maxMip+".0":"",t.lightMap?"#define USE_LIGHTMAP":"",t.aoMap?"#define USE_AOMAP":"",t.bumpMap?"#define USE_BUMPMAP":"",t.normalMap?"#define USE_NORMALMAP":"",t.normalMapObjectSpace?"#define USE_NORMALMAP_OBJECTSPACE":"",t.normalMapTangentSpace?"#define USE_NORMALMAP_TANGENTSPACE":"",t.packedNormalMap?"#define USE_PACKED_NORMALMAP":"",t.emissiveMap?"#define USE_EMISSIVEMAP":"",t.anisotropy?"#define USE_ANISOTROPY":"",t.anisotropyMap?"#define USE_ANISOTROPYMAP":"",t.clearcoat?"#define USE_CLEARCOAT":"",t.clearcoatMap?"#define USE_CLEARCOATMAP":"",t.clearcoatRoughnessMap?"#define USE_CLEARCOAT_ROUGHNESSMAP":"",t.clearcoatNormalMap?"#define USE_CLEARCOAT_NORMALMAP":"",t.dispersion?"#define USE_DISPERSION":"",t.iridescence?"#define USE_IRIDESCENCE":"",t.iridescenceMap?"#define USE_IRIDESCENCEMAP":"",t.iridescenceThicknessMap?"#define USE_IRIDESCENCE_THICKNESSMAP":"",t.specularMap?"#define USE_SPECULARMAP":"",t.specularColorMap?"#define USE_SPECULAR_COLORMAP":"",t.specularIntensityMap?"#define USE_SPECULAR_INTENSITYMAP":"",t.roughnessMap?"#define USE_ROUGHNESSMAP":"",t.metalnessMap?"#define USE_METALNESSMAP":"",t.alphaMap?"#define USE_ALPHAMAP":"",t.alphaTest?"#define USE_ALPHATEST":"",t.alphaHash?"#define USE_ALPHAHASH":"",t.sheen?"#define USE_SHEEN":"",t.sheenColorMap?"#define USE_SHEEN_COLORMAP":"",t.sheenRoughnessMap?"#define USE_SHEEN_ROUGHNESSMAP":"",t.transmission?"#define USE_TRANSMISSION":"",t.transmissionMap?"#define USE_TRANSMISSIONMAP":"",t.thicknessMap?"#define USE_THICKNESSMAP":"",t.vertexTangents&&t.flatShading===!1?"#define USE_TANGENT":"",t.vertexColors||t.instancingColor?"#define USE_COLOR":"",t.vertexAlphas||t.batchingColor?"#define USE_COLOR_ALPHA":"",t.vertexUv1s?"#define USE_UV1":"",t.vertexUv2s?"#define USE_UV2":"",t.vertexUv3s?"#define USE_UV3":"",t.pointsUvs?"#define USE_POINTS_UV":"",t.gradientMap?"#define USE_GRADIENTMAP":"",t.flatShading?"#define FLAT_SHADED":"",t.doubleSided?"#define DOUBLE_SIDED":"",t.flipSided?"#define FLIP_SIDED":"",t.shadowMapEnabled?"#define USE_SHADOWMAP":"",t.shadowMapEnabled?"#define "+l:"",t.premultipliedAlpha?"#define PREMULTIPLIED_ALPHA":"",t.numLightProbes>0?"#define USE_LIGHT_PROBES":"",t.numLightProbeGrids>0?"#define USE_LIGHT_PROBES_GRID":"",t.decodeVideoTexture?"#define DECODE_VIDEO_TEXTURE":"",t.decodeVideoTextureEmissive?"#define DECODE_VIDEO_TEXTURE_EMISSIVE":"",t.logarithmicDepthBuffer?"#define USE_LOGARITHMIC_DEPTH_BUFFER":"",t.reversedDepthBuffer?"#define USE_REVERSED_DEPTH_BUFFER":"","uniform mat4 viewMatrix;","uniform vec3 cameraPosition;","uniform bool isOrthographic;",t.toneMapping!==Gi?"#define TONE_MAPPING":"",t.toneMapping!==Gi?ft.tonemapping_pars_fragment:"",t.toneMapping!==Gi?y_("toneMapping",t.toneMapping):"",t.dithering?"#define DITHERING":"",t.opaque?"#define OPAQUE":"",ft.colorspace_pars_fragment,x_("linearToOutputTexel",t.outputColorSpace),b_(),t.useDepthPacking?"#define DEPTH_PACKING "+t.depthPacking:"",`
`].filter(Oa).join(`
`)),o=Qd(o),o=jm(o,t),o=Jm(o,t),a=Qd(a),a=jm(a,t),a=Jm(a,t),o=Qm(o),a=Qm(a),t.isRawShaderMaterial!==!0&&(y=`#version 300 es
`,g=[f,"#define attribute in","#define varying out","#define texture2D texture"].join(`
`)+`
`+g,m=["#define varying in",t.glslVersion===Dd?"":"layout(location = 0) out highp vec4 pc_fragColor;",t.glslVersion===Dd?"":"#define gl_FragColor pc_fragColor","#define gl_FragDepthEXT gl_FragDepth","#define texture2D texture","#define textureCube texture","#define texture2DProj textureProj","#define texture2DLodEXT textureLod","#define texture2DProjLodEXT textureProjLod","#define textureCubeLodEXT textureLod","#define texture2DGradEXT textureGrad","#define texture2DProjGradEXT textureProjGrad","#define textureCubeGradEXT textureGrad"].join(`
`)+`
`+m);let S=y+g+o,v=y+m+a,A=Km(r,r.VERTEX_SHADER,S),T=Km(r,r.FRAGMENT_SHADER,v);r.attachShader(x,A),r.attachShader(x,T),t.index0AttributeName!==void 0?r.bindAttribLocation(x,0,t.index0AttributeName):t.hasPositionAttribute===!0&&r.bindAttribLocation(x,0,"position"),r.linkProgram(x);function R(L){if(i.debug.checkShaderErrors){let O=r.getProgramInfoLog(x)||"",D=r.getShaderInfoLog(A)||"",U=r.getShaderInfoLog(T)||"",F=O.trim(),G=D.trim(),k=U.trim(),ee=!0,K=!0;if(r.getProgramParameter(x,r.LINK_STATUS)===!1)if(ee=!1,typeof i.debug.onShaderError=="function")i.debug.onShaderError(r,x,A,T);else{let pe=Zm(r,A,"vertex"),ue=Zm(r,T,"fragment");et("WebGLProgram: Shader Error "+r.getError()+" - VALIDATE_STATUS "+r.getProgramParameter(x,r.VALIDATE_STATUS)+`

Material Name: `+L.name+`
Material Type: `+L.type+`

Program Info Log: `+F+`
`+pe+`
`+ue)}else F!==""?Xe("WebGLProgram: Program Info Log:",F):(G===""||k==="")&&(K=!1);K&&(L.diagnostics={runnable:ee,programLog:F,vertexShader:{log:G,prefix:g},fragmentShader:{log:k,prefix:m}})}r.deleteShader(A),r.deleteShader(T),b=new go(r,x),w=E_(r,x)}let b;this.getUniforms=function(){return b===void 0&&R(this),b};let w;this.getAttributes=function(){return w===void 0&&R(this),w};let P=t.rendererExtensionParallelShaderCompile===!1;return this.isReady=function(){return P===!1&&(P=r.getProgramParameter(x,f_)),P},this.destroy=function(){n.releaseStatesOfProgram(this),r.deleteProgram(x),this.program=void 0},this.type=t.shaderType,this.name=t.shaderName,this.id=p_++,this.cacheKey=e,this.usedTimes=1,this.program=x,this.vertexShader=A,this.fragmentShader=T,this}var H_=0,$d=class{constructor(){this.shaderCache=new Map,this.materialCache=new Map}update(e,t,n){let r=this._getShaderCacheForMaterial(e);return r.has(t)===!1&&(r.add(t),t.usedTimes++),r.has(n)===!1&&(r.add(n),n.usedTimes++),this}remove(e){let t=this.materialCache.get(e);for(let n of t)n.usedTimes--,n.usedTimes===0&&this.shaderCache.delete(n.code);return this.materialCache.delete(e),this}getVertexShaderStage(e){return this._getShaderStage(e.vertexShader)}getFragmentShaderStage(e){return this._getShaderStage(e.fragmentShader)}dispose(){this.shaderCache.clear(),this.materialCache.clear()}_getShaderCacheForMaterial(e){let t=this.materialCache,n=t.get(e);return n===void 0&&(n=new Set,t.set(e,n)),n}_getShaderStage(e){let t=this.shaderCache,n=t.get(e);return n===void 0&&(n=new ef(e),t.set(e,n)),n}},ef=class{constructor(e){this.id=H_++,this.code=e,this.usedTimes=0}};function z_(i){return i===Kr||i===Da||i===Ba}function k_(i,e,t,n,r,s){let o=new ra,a=new $d,l=new Set,c=[],h=new Map,d=n.logarithmicDepthBuffer,u=n.precision,f={MeshDepthMaterial:"depth",MeshDistanceMaterial:"distance",MeshNormalMaterial:"normal",MeshBasicMaterial:"basic",MeshLambertMaterial:"lambert",MeshPhongMaterial:"phong",MeshToonMaterial:"toon",MeshStandardMaterial:"physical",MeshPhysicalMaterial:"physical",MeshMatcapMaterial:"matcap",LineBasicMaterial:"basic",LineDashedMaterial:"dashed",PointsMaterial:"points",ShadowMaterial:"shadow",SpriteMaterial:"sprite"};function p(b){return l.add(b),b===0?"uv":`uv${b}`}function x(b,w,P,L,O,D){let U=L.fog,F=O.geometry,G=b.isMeshStandardMaterial||b.isMeshLambertMaterial||b.isMeshPhongMaterial?L.environment:null,k=b.isMeshStandardMaterial||b.isMeshLambertMaterial&&!b.envMap||b.isMeshPhongMaterial&&!b.envMap,ee=e.get(b.envMap||G,k),K=ee&&ee.mapping===Aa?ee.image.height:null,pe=f[b.type];b.precision!==null&&(u=n.getMaxPrecision(b.precision),u!==b.precision&&Xe("WebGLProgram.getParameters:",b.precision,"not supported, using",u,"instead."));let ue=F.morphAttributes.position||F.morphAttributes.normal||F.morphAttributes.color,Te=ue!==void 0?ue.length:0,ht=0;F.morphAttributes.position!==void 0&&(ht=1),F.morphAttributes.normal!==void 0&&(ht=2),F.morphAttributes.color!==void 0&&(ht=3);let Ft,Ze,J,$;if(pe){let Ne=nr[pe];Ft=Ne.vertexShader,Ze=Ne.fragmentShader}else{Ft=b.vertexShader,Ze=b.fragmentShader;let Ne=a.getVertexShaderStage(b),en=a.getFragmentShaderStage(b);a.update(b,Ne,en),J=Ne.id,$=en.id}let ie=i.getRenderTarget(),Be=i.state.buffers.depth.getReversed(),je=O.isInstancedMesh===!0,Oe=O.isBatchedMesh===!0,St=!!b.map,Re=!!b.matcap,Q=!!ee,se=!!b.aoMap,oe=!!b.lightMap,fe=!!b.bumpMap&&b.wireframe===!1,xe=!!b.normalMap,Ye=!!b.displacementMap,He=!!b.emissiveMap,Qe=!!b.metalnessMap,rt=!!b.roughnessMap,I=b.anisotropy>0,It=b.clearcoat>0,xt=b.dispersion>0,C=b.iridescence>0,M=b.sheen>0,z=b.transmission>0,X=I&&!!b.anisotropyMap,Z=It&&!!b.clearcoatMap,he=It&&!!b.clearcoatNormalMap,me=It&&!!b.clearcoatRoughnessMap,j=C&&!!b.iridescenceMap,ne=C&&!!b.iridescenceThicknessMap,ve=M&&!!b.sheenColorMap,ke=M&&!!b.sheenRoughnessMap,Se=!!b.specularMap,ye=!!b.specularColorMap,Ke=!!b.specularIntensityMap,$e=z&&!!b.transmissionMap,ut=z&&!!b.thicknessMap,N=!!b.gradientMap,ge=!!b.alphaMap,te=b.alphaTest>0,be=!!b.alphaHash,Ce=!!b.extensions,ae=Gi;b.toneMapped&&(ie===null||ie.isXRRenderTarget===!0)&&(ae=i.toneMapping);let ze={shaderID:pe,shaderType:b.type,shaderName:b.name,vertexShader:Ft,fragmentShader:Ze,defines:b.defines,customVertexShaderID:J,customFragmentShaderID:$,isRawShaderMaterial:b.isRawShaderMaterial===!0,glslVersion:b.glslVersion,precision:u,batching:Oe,batchingColor:Oe&&O._colorsTexture!==null,instancing:je,instancingColor:je&&O.instanceColor!==null,instancingMorph:je&&O.morphTexture!==null,outputColorSpace:ie===null?i.outputColorSpace:ie.isXRRenderTarget===!0?ie.texture.colorSpace:Mt.workingColorSpace,alphaToCoverage:!!b.alphaToCoverage,map:St,matcap:Re,envMap:Q,envMapMode:Q&&ee.mapping,envMapCubeUVHeight:K,aoMap:se,lightMap:oe,bumpMap:fe,normalMap:xe,displacementMap:Ye,emissiveMap:He,normalMapObjectSpace:xe&&b.normalMapType===ym,normalMapTangentSpace:xe&&b.normalMapType===fh,packedNormalMap:xe&&b.normalMapType===fh&&z_(b.normalMap.format),metalnessMap:Qe,roughnessMap:rt,anisotropy:I,anisotropyMap:X,clearcoat:It,clearcoatMap:Z,clearcoatNormalMap:he,clearcoatRoughnessMap:me,dispersion:xt,iridescence:C,iridescenceMap:j,iridescenceThicknessMap:ne,sheen:M,sheenColorMap:ve,sheenRoughnessMap:ke,specularMap:Se,specularColorMap:ye,specularIntensityMap:Ke,transmission:z,transmissionMap:$e,thicknessMap:ut,gradientMap:N,opaque:b.transparent===!1&&b.blending===fr&&b.alphaToCoverage===!1,alphaMap:ge,alphaTest:te,alphaHash:be,combine:b.combine,mapUv:St&&p(b.map.channel),aoMapUv:se&&p(b.aoMap.channel),lightMapUv:oe&&p(b.lightMap.channel),bumpMapUv:fe&&p(b.bumpMap.channel),normalMapUv:xe&&p(b.normalMap.channel),displacementMapUv:Ye&&p(b.displacementMap.channel),emissiveMapUv:He&&p(b.emissiveMap.channel),metalnessMapUv:Qe&&p(b.metalnessMap.channel),roughnessMapUv:rt&&p(b.roughnessMap.channel),anisotropyMapUv:X&&p(b.anisotropyMap.channel),clearcoatMapUv:Z&&p(b.clearcoatMap.channel),clearcoatNormalMapUv:he&&p(b.clearcoatNormalMap.channel),clearcoatRoughnessMapUv:me&&p(b.clearcoatRoughnessMap.channel),iridescenceMapUv:j&&p(b.iridescenceMap.channel),iridescenceThicknessMapUv:ne&&p(b.iridescenceThicknessMap.channel),sheenColorMapUv:ve&&p(b.sheenColorMap.channel),sheenRoughnessMapUv:ke&&p(b.sheenRoughnessMap.channel),specularMapUv:Se&&p(b.specularMap.channel),specularColorMapUv:ye&&p(b.specularColorMap.channel),specularIntensityMapUv:Ke&&p(b.specularIntensityMap.channel),transmissionMapUv:$e&&p(b.transmissionMap.channel),thicknessMapUv:ut&&p(b.thicknessMap.channel),alphaMapUv:ge&&p(b.alphaMap.channel),vertexTangents:!!F.attributes.tangent&&(xe||I),vertexNormals:!!F.attributes.normal,vertexColors:b.vertexColors,vertexAlphas:b.vertexColors===!0&&!!F.attributes.color&&F.attributes.color.itemSize===4,pointsUvs:O.isPoints===!0&&!!F.attributes.uv&&(St||ge),fog:!!U,useFog:b.fog===!0,fogExp2:!!U&&U.isFogExp2,flatShading:b.wireframe===!1&&(b.flatShading===!0||F.attributes.normal===void 0&&xe===!1&&(b.isMeshLambertMaterial||b.isMeshPhongMaterial||b.isMeshStandardMaterial||b.isMeshPhysicalMaterial)),sizeAttenuation:b.sizeAttenuation===!0,logarithmicDepthBuffer:d,reversedDepthBuffer:Be,skinning:O.isSkinnedMesh===!0,hasPositionAttribute:F.attributes.position!==void 0,morphTargets:F.morphAttributes.position!==void 0,morphNormals:F.morphAttributes.normal!==void 0,morphColors:F.morphAttributes.color!==void 0,morphTargetsCount:Te,morphTextureStride:ht,numDirLights:w.directional.length,numPointLights:w.point.length,numSpotLights:w.spot.length,numSpotLightMaps:w.spotLightMap.length,numRectAreaLights:w.rectArea.length,numHemiLights:w.hemi.length,numDirLightShadows:w.directionalShadowMap.length,numPointLightShadows:w.pointShadowMap.length,numSpotLightShadows:w.spotShadowMap.length,numSpotLightShadowsWithMaps:w.numSpotLightShadowsWithMaps,numLightProbes:w.numLightProbes,numLightProbeGrids:D.length,numClippingPlanes:s.numPlanes,numClipIntersection:s.numIntersection,dithering:b.dithering,shadowMapEnabled:i.shadowMap.enabled&&P.length>0,shadowMapType:i.shadowMap.type,toneMapping:ae,decodeVideoTexture:St&&b.map.isVideoTexture===!0&&Mt.getTransfer(b.map.colorSpace)===Lt,decodeVideoTextureEmissive:He&&b.emissiveMap.isVideoTexture===!0&&Mt.getTransfer(b.emissiveMap.colorSpace)===Lt,premultipliedAlpha:b.premultipliedAlpha,doubleSided:b.side===wn,flipSided:b.side===jn,useDepthPacking:b.depthPacking>=0,depthPacking:b.depthPacking||0,index0AttributeName:b.index0AttributeName,extensionClipCullDistance:Ce&&b.extensions.clipCullDistance===!0&&t.has("WEBGL_clip_cull_distance"),extensionMultiDraw:(Ce&&b.extensions.multiDraw===!0||Oe)&&t.has("WEBGL_multi_draw"),rendererExtensionParallelShaderCompile:t.has("KHR_parallel_shader_compile"),customProgramCacheKey:b.customProgramCacheKey()};return ze.vertexUv1s=l.has(1),ze.vertexUv2s=l.has(2),ze.vertexUv3s=l.has(3),l.clear(),ze}function g(b){let w=[];if(b.shaderID?w.push(b.shaderID):(w.push(b.customVertexShaderID),w.push(b.customFragmentShaderID)),b.defines!==void 0)for(let P in b.defines)w.push(P),w.push(b.defines[P]);return b.isRawShaderMaterial===!1&&(m(w,b),y(w,b),w.push(i.outputColorSpace)),w.push(b.customProgramCacheKey),w.join()}function m(b,w){b.push(w.precision),b.push(w.outputColorSpace),b.push(w.envMapMode),b.push(w.envMapCubeUVHeight),b.push(w.mapUv),b.push(w.alphaMapUv),b.push(w.lightMapUv),b.push(w.aoMapUv),b.push(w.bumpMapUv),b.push(w.normalMapUv),b.push(w.displacementMapUv),b.push(w.emissiveMapUv),b.push(w.metalnessMapUv),b.push(w.roughnessMapUv),b.push(w.anisotropyMapUv),b.push(w.clearcoatMapUv),b.push(w.clearcoatNormalMapUv),b.push(w.clearcoatRoughnessMapUv),b.push(w.iridescenceMapUv),b.push(w.iridescenceThicknessMapUv),b.push(w.sheenColorMapUv),b.push(w.sheenRoughnessMapUv),b.push(w.specularMapUv),b.push(w.specularColorMapUv),b.push(w.specularIntensityMapUv),b.push(w.transmissionMapUv),b.push(w.thicknessMapUv),b.push(w.combine),b.push(w.fogExp2),b.push(w.sizeAttenuation),b.push(w.morphTargetsCount),b.push(w.morphAttributeCount),b.push(w.numDirLights),b.push(w.numPointLights),b.push(w.numSpotLights),b.push(w.numSpotLightMaps),b.push(w.numHemiLights),b.push(w.numRectAreaLights),b.push(w.numDirLightShadows),b.push(w.numPointLightShadows),b.push(w.numSpotLightShadows),b.push(w.numSpotLightShadowsWithMaps),b.push(w.numLightProbes),b.push(w.shadowMapType),b.push(w.toneMapping),b.push(w.numClippingPlanes),b.push(w.numClipIntersection),b.push(w.depthPacking)}function y(b,w){o.disableAll(),w.instancing&&o.enable(0),w.instancingColor&&o.enable(1),w.instancingMorph&&o.enable(2),w.matcap&&o.enable(3),w.envMap&&o.enable(4),w.normalMapObjectSpace&&o.enable(5),w.normalMapTangentSpace&&o.enable(6),w.clearcoat&&o.enable(7),w.iridescence&&o.enable(8),w.alphaTest&&o.enable(9),w.vertexColors&&o.enable(10),w.vertexAlphas&&o.enable(11),w.vertexUv1s&&o.enable(12),w.vertexUv2s&&o.enable(13),w.vertexUv3s&&o.enable(14),w.vertexTangents&&o.enable(15),w.anisotropy&&o.enable(16),w.alphaHash&&o.enable(17),w.batching&&o.enable(18),w.dispersion&&o.enable(19),w.batchingColor&&o.enable(20),w.gradientMap&&o.enable(21),w.packedNormalMap&&o.enable(22),w.vertexNormals&&o.enable(23),b.push(o.mask),o.disableAll(),w.fog&&o.enable(0),w.useFog&&o.enable(1),w.flatShading&&o.enable(2),w.logarithmicDepthBuffer&&o.enable(3),w.reversedDepthBuffer&&o.enable(4),w.skinning&&o.enable(5),w.morphTargets&&o.enable(6),w.morphNormals&&o.enable(7),w.morphColors&&o.enable(8),w.premultipliedAlpha&&o.enable(9),w.shadowMapEnabled&&o.enable(10),w.doubleSided&&o.enable(11),w.flipSided&&o.enable(12),w.useDepthPacking&&o.enable(13),w.dithering&&o.enable(14),w.transmission&&o.enable(15),w.sheen&&o.enable(16),w.opaque&&o.enable(17),w.pointsUvs&&o.enable(18),w.decodeVideoTexture&&o.enable(19),w.decodeVideoTextureEmissive&&o.enable(20),w.alphaToCoverage&&o.enable(21),w.numLightProbeGrids>0&&o.enable(22),w.hasPositionAttribute&&o.enable(23),b.push(o.mask)}function S(b){let w=f[b.type],P;if(w){let L=nr[w];P=Vi.clone(L.uniforms)}else P=b.uniforms;return P}function v(b,w){let P=h.get(w);return P!==void 0?++P.usedTimes:(P=new U_(i,w,b,r),c.push(P),h.set(w,P)),P}function A(b){if(--b.usedTimes===0){let w=c.indexOf(b);c[w]=c[c.length-1],c.pop(),h.delete(b.cacheKey),b.destroy()}}function T(b){a.remove(b)}function R(){a.dispose()}return{getParameters:x,getProgramCacheKey:g,getUniforms:S,acquireProgram:v,releaseProgram:A,releaseShaderCache:T,programs:c,dispose:R}}function G_(){let i=new WeakMap;function e(o){return i.has(o)}function t(o){let a=i.get(o);return a===void 0&&(a={},i.set(o,a)),a}function n(o){i.delete(o)}function r(o,a,l){i.get(o)[a]=l}function s(){i=new WeakMap}return{has:e,get:t,remove:n,update:r,dispose:s}}function V_(i,e){return i.groupOrder!==e.groupOrder?i.groupOrder-e.groupOrder:i.renderOrder!==e.renderOrder?i.renderOrder-e.renderOrder:i.material.id!==e.material.id?i.material.id-e.material.id:i.materialVariant!==e.materialVariant?i.materialVariant-e.materialVariant:i.z!==e.z?i.z-e.z:i.id-e.id}function e0(i,e){return i.groupOrder!==e.groupOrder?i.groupOrder-e.groupOrder:i.renderOrder!==e.renderOrder?i.renderOrder-e.renderOrder:i.z!==e.z?e.z-i.z:i.id-e.id}function t0(){let i=[],e=0,t=[],n=[],r=[];function s(){e=0,t.length=0,n.length=0,r.length=0}function o(u){let f=0;return u.isInstancedMesh&&(f+=2),u.isSkinnedMesh&&(f+=1),f}function a(u,f,p,x,g,m){let y=i[e];return y===void 0?(y={id:u.id,object:u,geometry:f,material:p,materialVariant:o(u),groupOrder:x,renderOrder:u.renderOrder,z:g,group:m},i[e]=y):(y.id=u.id,y.object=u,y.geometry=f,y.material=p,y.materialVariant=o(u),y.groupOrder=x,y.renderOrder=u.renderOrder,y.z=g,y.group=m),e++,y}function l(u,f,p,x,g,m){let y=a(u,f,p,x,g,m);p.transmission>0?n.push(y):p.transparent===!0?r.push(y):t.push(y)}function c(u,f,p,x,g,m){let y=a(u,f,p,x,g,m);p.transmission>0?n.unshift(y):p.transparent===!0?r.unshift(y):t.unshift(y)}function h(u,f,p){t.length>1&&t.sort(u||V_),n.length>1&&n.sort(f||e0),r.length>1&&r.sort(f||e0),p&&(t.reverse(),n.reverse(),r.reverse())}function d(){for(let u=e,f=i.length;u<f;u++){let p=i[u];if(p.id===null)break;p.id=null,p.object=null,p.geometry=null,p.material=null,p.group=null}}return{opaque:t,transmissive:n,transparent:r,init:s,push:l,unshift:c,finish:d,sort:h}}function W_(){let i=new WeakMap;function e(n,r){let s=i.get(n),o;return s===void 0?(o=new t0,i.set(n,[o])):r>=s.length?(o=new t0,s.push(o)):o=s[r],o}function t(){i=new WeakMap}return{get:e,dispose:t}}function X_(){let i={};return{get:function(e){if(i[e.id]!==void 0)return i[e.id];let t;switch(e.type){case"DirectionalLight":t={direction:new _,color:new re};break;case"SpotLight":t={position:new _,direction:new _,color:new re,distance:0,coneCos:0,penumbraCos:0,decay:0};break;case"PointLight":t={position:new _,color:new re,distance:0,decay:0};break;case"HemisphereLight":t={direction:new _,skyColor:new re,groundColor:new re};break;case"RectAreaLight":t={color:new re,position:new _,halfWidth:new _,halfHeight:new _};break}return i[e.id]=t,t}}}function Y_(){let i={};return{get:function(e){if(i[e.id]!==void 0)return i[e.id];let t;switch(e.type){case"DirectionalLight":t={shadowIntensity:1,shadowBias:0,shadowNormalBias:0,shadowRadius:1,shadowMapSize:new Y};break;case"SpotLight":t={shadowIntensity:1,shadowBias:0,shadowNormalBias:0,shadowRadius:1,shadowMapSize:new Y};break;case"PointLight":t={shadowIntensity:1,shadowBias:0,shadowNormalBias:0,shadowRadius:1,shadowMapSize:new Y,shadowCameraNear:1,shadowCameraFar:1e3};break}return i[e.id]=t,t}}}var K_=0;function q_(i,e){return(e.castShadow?2:0)-(i.castShadow?2:0)+(e.map?1:0)-(i.map?1:0)}function Z_(i){let e=new X_,t=Y_(),n={version:0,hash:{directionalLength:-1,pointLength:-1,spotLength:-1,rectAreaLength:-1,hemiLength:-1,numDirectionalShadows:-1,numPointShadows:-1,numSpotShadows:-1,numSpotMaps:-1,numLightProbes:-1},ambient:[0,0,0],probe:[],directional:[],directionalShadow:[],directionalShadowMap:[],directionalShadowMatrix:[],spot:[],spotLightMap:[],spotShadow:[],spotShadowMap:[],spotLightMatrix:[],rectArea:[],rectAreaLTC1:null,rectAreaLTC2:null,point:[],pointShadow:[],pointShadowMap:[],pointShadowMatrix:[],hemi:[],numSpotLightShadowsWithMaps:0,numLightProbes:0};for(let c=0;c<9;c++)n.probe.push(new _);let r=new _,s=new Ve,o=new Ve;function a(c){let h=0,d=0,u=0;for(let w=0;w<9;w++)n.probe[w].set(0,0,0);let f=0,p=0,x=0,g=0,m=0,y=0,S=0,v=0,A=0,T=0,R=0;c.sort(q_);for(let w=0,P=c.length;w<P;w++){let L=c[w],O=L.color,D=L.intensity,U=L.distance,F=null;if(L.shadow&&L.shadow.map&&(L.shadow.map.texture.format===Kr?F=L.shadow.map.texture:F=L.shadow.map.depthTexture||L.shadow.map.texture),L.isAmbientLight)h+=O.r*D,d+=O.g*D,u+=O.b*D;else if(L.isLightProbe){for(let G=0;G<9;G++)n.probe[G].addScaledVector(L.sh.coefficients[G],D);R++}else if(L.isDirectionalLight){let G=e.get(L);if(G.color.copy(L.color).multiplyScalar(L.intensity),L.castShadow){let k=L.shadow,ee=t.get(L);ee.shadowIntensity=k.intensity,ee.shadowBias=k.bias,ee.shadowNormalBias=k.normalBias,ee.shadowRadius=k.radius,ee.shadowMapSize=k.mapSize,n.directionalShadow[f]=ee,n.directionalShadowMap[f]=F,n.directionalShadowMatrix[f]=L.shadow.matrix,y++}n.directional[f]=G,f++}else if(L.isSpotLight){let G=e.get(L);G.position.setFromMatrixPosition(L.matrixWorld),G.color.copy(O).multiplyScalar(D),G.distance=U,G.coneCos=Math.cos(L.angle),G.penumbraCos=Math.cos(L.angle*(1-L.penumbra)),G.decay=L.decay,n.spot[x]=G;let k=L.shadow;if(L.map&&(n.spotLightMap[A]=L.map,A++,k.updateMatrices(L),L.castShadow&&T++),n.spotLightMatrix[x]=k.matrix,L.castShadow){let ee=t.get(L);ee.shadowIntensity=k.intensity,ee.shadowBias=k.bias,ee.shadowNormalBias=k.normalBias,ee.shadowRadius=k.radius,ee.shadowMapSize=k.mapSize,n.spotShadow[x]=ee,n.spotShadowMap[x]=F,v++}x++}else if(L.isRectAreaLight){let G=e.get(L);G.color.copy(O).multiplyScalar(D),G.halfWidth.set(L.width*.5,0,0),G.halfHeight.set(0,L.height*.5,0),n.rectArea[g]=G,g++}else if(L.isPointLight){let G=e.get(L);if(G.color.copy(L.color).multiplyScalar(L.intensity),G.distance=L.distance,G.decay=L.decay,L.castShadow){let k=L.shadow,ee=t.get(L);ee.shadowIntensity=k.intensity,ee.shadowBias=k.bias,ee.shadowNormalBias=k.normalBias,ee.shadowRadius=k.radius,ee.shadowMapSize=k.mapSize,ee.shadowCameraNear=k.camera.near,ee.shadowCameraFar=k.camera.far,n.pointShadow[p]=ee,n.pointShadowMap[p]=F,n.pointShadowMatrix[p]=L.shadow.matrix,S++}n.point[p]=G,p++}else if(L.isHemisphereLight){let G=e.get(L);G.skyColor.copy(L.color).multiplyScalar(D),G.groundColor.copy(L.groundColor).multiplyScalar(D),n.hemi[m]=G,m++}}g>0&&(i.has("OES_texture_float_linear")===!0?(n.rectAreaLTC1=Ee.LTC_FLOAT_1,n.rectAreaLTC2=Ee.LTC_FLOAT_2):(n.rectAreaLTC1=Ee.LTC_HALF_1,n.rectAreaLTC2=Ee.LTC_HALF_2)),n.ambient[0]=h,n.ambient[1]=d,n.ambient[2]=u;let b=n.hash;(b.directionalLength!==f||b.pointLength!==p||b.spotLength!==x||b.rectAreaLength!==g||b.hemiLength!==m||b.numDirectionalShadows!==y||b.numPointShadows!==S||b.numSpotShadows!==v||b.numSpotMaps!==A||b.numLightProbes!==R)&&(n.directional.length=f,n.spot.length=x,n.rectArea.length=g,n.point.length=p,n.hemi.length=m,n.directionalShadow.length=y,n.directionalShadowMap.length=y,n.pointShadow.length=S,n.pointShadowMap.length=S,n.spotShadow.length=v,n.spotShadowMap.length=v,n.directionalShadowMatrix.length=y,n.pointShadowMatrix.length=S,n.spotLightMatrix.length=v+A-T,n.spotLightMap.length=A,n.numSpotLightShadowsWithMaps=T,n.numLightProbes=R,b.directionalLength=f,b.pointLength=p,b.spotLength=x,b.rectAreaLength=g,b.hemiLength=m,b.numDirectionalShadows=y,b.numPointShadows=S,b.numSpotShadows=v,b.numSpotMaps=A,b.numLightProbes=R,n.version=K_++)}function l(c,h){let d=0,u=0,f=0,p=0,x=0,g=h.matrixWorldInverse;for(let m=0,y=c.length;m<y;m++){let S=c[m];if(S.isDirectionalLight){let v=n.directional[d];v.direction.setFromMatrixPosition(S.matrixWorld),r.setFromMatrixPosition(S.target.matrixWorld),v.direction.sub(r),v.direction.transformDirection(g),d++}else if(S.isSpotLight){let v=n.spot[f];v.position.setFromMatrixPosition(S.matrixWorld),v.position.applyMatrix4(g),v.direction.setFromMatrixPosition(S.matrixWorld),r.setFromMatrixPosition(S.target.matrixWorld),v.direction.sub(r),v.direction.transformDirection(g),f++}else if(S.isRectAreaLight){let v=n.rectArea[p];v.position.setFromMatrixPosition(S.matrixWorld),v.position.applyMatrix4(g),o.identity(),s.copy(S.matrixWorld),s.premultiply(g),o.extractRotation(s),v.halfWidth.set(S.width*.5,0,0),v.halfHeight.set(0,S.height*.5,0),v.halfWidth.applyMatrix4(o),v.halfHeight.applyMatrix4(o),p++}else if(S.isPointLight){let v=n.point[u];v.position.setFromMatrixPosition(S.matrixWorld),v.position.applyMatrix4(g),u++}else if(S.isHemisphereLight){let v=n.hemi[x];v.direction.setFromMatrixPosition(S.matrixWorld),v.direction.transformDirection(g),x++}}}return{setup:a,setupView:l,state:n}}function n0(i){let e=new Z_(i),t=[],n=[],r=[];function s(u){d.camera=u,t.length=0,n.length=0,r.length=0}function o(u){t.push(u)}function a(u){n.push(u)}function l(u){r.push(u)}function c(){e.setup(t)}function h(u){e.setupView(t,u)}let d={lightsArray:t,shadowsArray:n,lightProbeGridArray:r,camera:null,lights:e,transmissionRenderTarget:{},textureUnits:0};return{init:s,state:d,setupLights:c,setupLightsView:h,pushLight:o,pushShadow:a,pushLightProbeGrid:l}}function j_(i){let e=new WeakMap;function t(r,s=0){let o=e.get(r),a;return o===void 0?(a=new n0(i),e.set(r,[a])):s>=o.length?(a=new n0(i),o.push(a)):a=o[s],a}function n(){e=new WeakMap}return{get:t,dispose:n}}var J_=`void main() {
	gl_Position = vec4( position, 1.0 );
}`,Q_=`uniform sampler2D shadow_pass;
uniform vec2 resolution;
uniform float radius;
void main() {
	const float samples = float( VSM_SAMPLES );
	float mean = 0.0;
	float squared_mean = 0.0;
	float uvStride = samples <= 1.0 ? 0.0 : 2.0 / ( samples - 1.0 );
	float uvStart = samples <= 1.0 ? 0.0 : - 1.0;
	for ( float i = 0.0; i < samples; i ++ ) {
		float uvOffset = uvStart + i * uvStride;
		#ifdef HORIZONTAL_PASS
			vec2 distribution = texture2D( shadow_pass, ( gl_FragCoord.xy + vec2( uvOffset, 0.0 ) * radius ) / resolution ).rg;
			mean += distribution.x;
			squared_mean += distribution.y * distribution.y + distribution.x * distribution.x;
		#else
			float depth = texture2D( shadow_pass, ( gl_FragCoord.xy + vec2( 0.0, uvOffset ) * radius ) / resolution ).r;
			mean += depth;
			squared_mean += depth * depth;
		#endif
	}
	mean = mean / samples;
	squared_mean = squared_mean / samples;
	float std_dev = sqrt( max( 0.0, squared_mean - mean * mean ) );
	gl_FragColor = vec4( mean, std_dev, 0.0, 1.0 );
}`,$_=[new _(1,0,0),new _(-1,0,0),new _(0,1,0),new _(0,-1,0),new _(0,0,1),new _(0,0,-1)],eT=[new _(0,-1,0),new _(0,-1,0),new _(0,0,1),new _(0,0,-1),new _(0,-1,0),new _(0,-1,0)],i0=new Ve,Na=new _,Kd=new _;function tT(i,e,t){let n=new oo,r=new Y,s=new Y,o=new qe,a=new pc,l=new mc,c={},h=t.maxTextureSize,d={[dr]:jn,[jn]:dr,[wn]:wn},u=new at({defines:{VSM_SAMPLES:8},uniforms:{shadow_pass:{value:null},resolution:{value:new Y},radius:{value:4}},vertexShader:J_,fragmentShader:Q_}),f=u.clone();f.defines.HORIZONTAL_PASS=1;let p=new Dt;p.setAttribute("position",new nn(new Float32Array([-1,-1,.5,3,-1,.5,-1,3,.5]),3));let x=new Ae(p,u),g=this;this.enabled=!1,this.autoUpdate=!0,this.needsUpdate=!1,this.type=vs;let m=this.type;this.render=function(T,R,b){if(g.enabled===!1||g.autoUpdate===!1&&g.needsUpdate===!1||T.length===0)return;this.type===jp&&(Xe("WebGLShadowMap: PCFSoftShadowMap has been deprecated. Using PCFShadowMap instead."),this.type=vs);let w=i.getRenderTarget(),P=i.getActiveCubeFace(),L=i.getActiveMipmapLevel(),O=i.state;O.setBlending(Ai),O.buffers.depth.getReversed()===!0?O.buffers.color.setClear(0,0,0,0):O.buffers.color.setClear(1,1,1,1),O.buffers.depth.setTest(!0),O.setScissorTest(!1);let D=m!==this.type;D&&R.traverse(function(U){U.material&&(Array.isArray(U.material)?U.material.forEach(F=>F.needsUpdate=!0):U.material.needsUpdate=!0)});for(let U=0,F=T.length;U<F;U++){let G=T[U],k=G.shadow;if(k===void 0){Xe("WebGLShadowMap:",G,"has no shadow.");continue}if(k.autoUpdate===!1&&k.needsUpdate===!1)continue;r.copy(k.mapSize);let ee=k.getFrameExtents();r.multiply(ee),s.copy(k.mapSize),(r.x>h||r.y>h)&&(r.x>h&&(s.x=Math.floor(h/ee.x),r.x=s.x*ee.x,k.mapSize.x=s.x),r.y>h&&(s.y=Math.floor(h/ee.y),r.y=s.y*ee.y,k.mapSize.y=s.y));let K=i.state.buffers.depth.getReversed();if(k.camera._reversedDepth=K,k.map===null||D===!0){if(k.map!==null&&(k.map.depthTexture!==null&&(k.map.depthTexture.dispose(),k.map.depthTexture=null),k.map.dispose()),this.type===ho){if(G.isPointLight){Xe("WebGLShadowMap: VSM shadow maps are not supported for PointLights. Use PCF or BasicShadowMap instead.");continue}k.map=new Nt(r.x,r.y,{format:Kr,type:Kt,minFilter:xn,magFilter:xn,generateMipmaps:!1}),k.map.texture.name=G.name+".shadowMap",k.map.depthTexture=new ki(r.x,r.y,Ri),k.map.depthTexture.name=G.name+".shadowMapDepth",k.map.depthTexture.format=Qi,k.map.depthTexture.compareFunction=null,k.map.depthTexture.minFilter=Zt,k.map.depthTexture.magFilter=Zt}else G.isPointLight?(k.map=new yh(r.x),k.map.depthTexture=new ac(r.x,vi)):(k.map=new Nt(r.x,r.y),k.map.depthTexture=new ki(r.x,r.y,vi)),k.map.depthTexture.name=G.name+".shadowMap",k.map.depthTexture.format=Qi,this.type===vs?(k.map.depthTexture.compareFunction=K?mh:ph,k.map.depthTexture.minFilter=xn,k.map.depthTexture.magFilter=xn):(k.map.depthTexture.compareFunction=null,k.map.depthTexture.minFilter=Zt,k.map.depthTexture.magFilter=Zt);k.camera.updateProjectionMatrix()}let pe=k.map.isWebGLCubeRenderTarget?6:1;for(let ue=0;ue<pe;ue++){if(k.map.isWebGLCubeRenderTarget)i.setRenderTarget(k.map,ue),i.clear();else{ue===0&&(i.setRenderTarget(k.map),i.clear());let Te=k.getViewport(ue);o.set(s.x*Te.x,s.y*Te.y,s.x*Te.z,s.y*Te.w),O.viewport(o)}if(G.isPointLight){let Te=k.camera,ht=k.matrix,Ft=G.distance||Te.far;Ft!==Te.far&&(Te.far=Ft,Te.updateProjectionMatrix()),Na.setFromMatrixPosition(G.matrixWorld),Te.position.copy(Na),Kd.copy(Te.position),Kd.add($_[ue]),Te.up.copy(eT[ue]),Te.lookAt(Kd),Te.updateMatrixWorld(),ht.makeTranslation(-Na.x,-Na.y,-Na.z),i0.multiplyMatrices(Te.projectionMatrix,Te.matrixWorldInverse),k._frustum.setFromProjectionMatrix(i0,Te.coordinateSystem,Te.reversedDepth)}else k.updateMatrices(G);n=k.getFrustum(),v(R,b,k.camera,G,this.type)}k.isPointLightShadow!==!0&&this.type===ho&&y(k,b),k.needsUpdate=!1}m=this.type,g.needsUpdate=!1,i.setRenderTarget(w,P,L)};function y(T,R){let b=e.update(x);u.defines.VSM_SAMPLES!==T.blurSamples&&(u.defines.VSM_SAMPLES=T.blurSamples,f.defines.VSM_SAMPLES=T.blurSamples,u.needsUpdate=!0,f.needsUpdate=!0),T.mapPass===null&&(T.mapPass=new Nt(r.x,r.y,{format:Kr,type:Kt})),u.uniforms.shadow_pass.value=T.map.depthTexture,u.uniforms.resolution.value=T.mapSize,u.uniforms.radius.value=T.radius,i.setRenderTarget(T.mapPass),i.clear(),i.renderBufferDirect(R,null,b,u,x,null),f.uniforms.shadow_pass.value=T.mapPass.texture,f.uniforms.resolution.value=T.mapSize,f.uniforms.radius.value=T.radius,i.setRenderTarget(T.map),i.clear(),i.renderBufferDirect(R,null,b,f,x,null)}function S(T,R,b,w){let P=null,L=b.isPointLight===!0?T.customDistanceMaterial:T.customDepthMaterial;if(L!==void 0)P=L;else if(P=b.isPointLight===!0?l:a,i.localClippingEnabled&&R.clipShadows===!0&&Array.isArray(R.clippingPlanes)&&R.clippingPlanes.length!==0||R.displacementMap&&R.displacementScale!==0||R.alphaMap&&R.alphaTest>0||R.map&&R.alphaTest>0||R.alphaToCoverage===!0){let O=P.uuid,D=R.uuid,U=c[O];U===void 0&&(U={},c[O]=U);let F=U[D];F===void 0&&(F=P.clone(),U[D]=F,R.addEventListener("dispose",A)),P=F}if(P.visible=R.visible,P.wireframe=R.wireframe,w===ho?P.side=R.shadowSide!==null?R.shadowSide:R.side:P.side=R.shadowSide!==null?R.shadowSide:d[R.side],P.alphaMap=R.alphaMap,P.alphaTest=R.alphaToCoverage===!0?.5:R.alphaTest,P.map=R.map,P.clipShadows=R.clipShadows,P.clippingPlanes=R.clippingPlanes,P.clipIntersection=R.clipIntersection,P.displacementMap=R.displacementMap,P.displacementScale=R.displacementScale,P.displacementBias=R.displacementBias,P.wireframeLinewidth=R.wireframeLinewidth,P.linewidth=R.linewidth,b.isPointLight===!0&&P.isMeshDistanceMaterial===!0){let O=i.properties.get(P);O.light=b}return P}function v(T,R,b,w,P){if(T.visible===!1)return;if(T.layers.test(R.layers)&&(T.isMesh||T.isLine||T.isPoints)&&(T.castShadow||T.receiveShadow&&P===ho)&&(!T.frustumCulled||n.intersectsObject(T))){T.modelViewMatrix.multiplyMatrices(b.matrixWorldInverse,T.matrixWorld);let D=e.update(T),U=T.material;if(Array.isArray(U)){let F=D.groups;for(let G=0,k=F.length;G<k;G++){let ee=F[G],K=U[ee.materialIndex];if(K&&K.visible){let pe=S(T,K,w,P);T.onBeforeShadow(i,T,R,b,D,pe,ee),i.renderBufferDirect(b,null,D,pe,T,ee),T.onAfterShadow(i,T,R,b,D,pe,ee)}}}else if(U.visible){let F=S(T,U,w,P);T.onBeforeShadow(i,T,R,b,D,F,null),i.renderBufferDirect(b,null,D,F,T,null),T.onAfterShadow(i,T,R,b,D,F,null)}}let O=T.children;for(let D=0,U=O.length;D<U;D++)v(O[D],R,b,w,P)}function A(T){T.target.removeEventListener("dispose",A);for(let b in c){let w=c[b],P=T.target.uuid;P in w&&(w[P].dispose(),delete w[P])}}}function nT(i,e){function t(){let N=!1,ge=new qe,te=null,be=new qe(0,0,0,0);return{setMask:function(Ce){te!==Ce&&!N&&(i.colorMask(Ce,Ce,Ce,Ce),te=Ce)},setLocked:function(Ce){N=Ce},setClear:function(Ce,ae,ze,Ne,en){en===!0&&(Ce*=Ne,ae*=Ne,ze*=Ne),ge.set(Ce,ae,ze,Ne),be.equals(ge)===!1&&(i.clearColor(Ce,ae,ze,Ne),be.copy(ge))},reset:function(){N=!1,te=null,be.set(-1,0,0,0)}}}function n(){let N=!1,ge=!1,te=null,be=null,Ce=null;return{setReversed:function(ae){if(ge!==ae){let ze=e.get("EXT_clip_control");ae?ze.clipControlEXT(ze.LOWER_LEFT_EXT,ze.ZERO_TO_ONE_EXT):ze.clipControlEXT(ze.LOWER_LEFT_EXT,ze.NEGATIVE_ONE_TO_ONE_EXT),ge=ae;let Ne=Ce;Ce=null,this.setClear(Ne)}},getReversed:function(){return ge},setTest:function(ae){ae?ie(i.DEPTH_TEST):Be(i.DEPTH_TEST)},setMask:function(ae){te!==ae&&!N&&(i.depthMask(ae),te=ae)},setFunc:function(ae){if(ge&&(ae=Cm[ae]),be!==ae){switch(ae){case Vl:i.depthFunc(i.NEVER);break;case Wl:i.depthFunc(i.ALWAYS);break;case Xl:i.depthFunc(i.LESS);break;case ds:i.depthFunc(i.LEQUAL);break;case Yl:i.depthFunc(i.EQUAL);break;case Kl:i.depthFunc(i.GEQUAL);break;case ql:i.depthFunc(i.GREATER);break;case Zl:i.depthFunc(i.NOTEQUAL);break;default:i.depthFunc(i.LEQUAL)}be=ae}},setLocked:function(ae){N=ae},setClear:function(ae){Ce!==ae&&(Ce=ae,ge&&(ae=1-ae),i.clearDepth(ae))},reset:function(){N=!1,te=null,be=null,Ce=null,ge=!1}}}function r(){let N=!1,ge=null,te=null,be=null,Ce=null,ae=null,ze=null,Ne=null,en=null;return{setTest:function(Wt){N||(Wt?ie(i.STENCIL_TEST):Be(i.STENCIL_TEST))},setMask:function(Wt){ge!==Wt&&!N&&(i.stencilMask(Wt),ge=Wt)},setFunc:function(Wt,Ki,qi){(te!==Wt||be!==Ki||Ce!==qi)&&(i.stencilFunc(Wt,Ki,qi),te=Wt,be=Ki,Ce=qi)},setOp:function(Wt,Ki,qi){(ae!==Wt||ze!==Ki||Ne!==qi)&&(i.stencilOp(Wt,Ki,qi),ae=Wt,ze=Ki,Ne=qi)},setLocked:function(Wt){N=Wt},setClear:function(Wt){en!==Wt&&(i.clearStencil(Wt),en=Wt)},reset:function(){N=!1,ge=null,te=null,be=null,Ce=null,ae=null,ze=null,Ne=null,en=null}}}let s=new t,o=new n,a=new r,l=new WeakMap,c=new WeakMap,h={},d={},u={},f=new WeakMap,p=[],x=null,g=!1,m=null,y=null,S=null,v=null,A=null,T=null,R=null,b=new re(0,0,0),w=0,P=!1,L=null,O=null,D=null,U=null,F=null,G=i.getParameter(i.MAX_COMBINED_TEXTURE_IMAGE_UNITS),k=!1,ee=0,K=i.getParameter(i.VERSION);K.indexOf("WebGL")!==-1?(ee=parseFloat(/^WebGL (\d)/.exec(K)[1]),k=ee>=1):K.indexOf("OpenGL ES")!==-1&&(ee=parseFloat(/^OpenGL ES (\d)/.exec(K)[1]),k=ee>=2);let pe=null,ue={},Te=i.getParameter(i.SCISSOR_BOX),ht=i.getParameter(i.VIEWPORT),Ft=new qe().fromArray(Te),Ze=new qe().fromArray(ht);function J(N,ge,te,be){let Ce=new Uint8Array(4),ae=i.createTexture();i.bindTexture(N,ae),i.texParameteri(N,i.TEXTURE_MIN_FILTER,i.NEAREST),i.texParameteri(N,i.TEXTURE_MAG_FILTER,i.NEAREST);for(let ze=0;ze<te;ze++)N===i.TEXTURE_3D||N===i.TEXTURE_2D_ARRAY?i.texImage3D(ge,0,i.RGBA,1,1,be,0,i.RGBA,i.UNSIGNED_BYTE,Ce):i.texImage2D(ge+ze,0,i.RGBA,1,1,0,i.RGBA,i.UNSIGNED_BYTE,Ce);return ae}let $={};$[i.TEXTURE_2D]=J(i.TEXTURE_2D,i.TEXTURE_2D,1),$[i.TEXTURE_CUBE_MAP]=J(i.TEXTURE_CUBE_MAP,i.TEXTURE_CUBE_MAP_POSITIVE_X,6),$[i.TEXTURE_2D_ARRAY]=J(i.TEXTURE_2D_ARRAY,i.TEXTURE_2D_ARRAY,1,1),$[i.TEXTURE_3D]=J(i.TEXTURE_3D,i.TEXTURE_3D,1,1),s.setClear(0,0,0,1),o.setClear(1),a.setClear(0),ie(i.DEPTH_TEST),o.setFunc(ds),fe(!1),xe(gd),ie(i.CULL_FACE),se(Ai);function ie(N){h[N]!==!0&&(i.enable(N),h[N]=!0)}function Be(N){h[N]!==!1&&(i.disable(N),h[N]=!1)}function je(N,ge){return u[N]!==ge?(i.bindFramebuffer(N,ge),u[N]=ge,N===i.DRAW_FRAMEBUFFER&&(u[i.FRAMEBUFFER]=ge),N===i.FRAMEBUFFER&&(u[i.DRAW_FRAMEBUFFER]=ge),!0):!1}function Oe(N,ge){let te=p,be=!1;if(N){te=f.get(ge),te===void 0&&(te=[],f.set(ge,te));let Ce=N.textures;if(te.length!==Ce.length||te[0]!==i.COLOR_ATTACHMENT0){for(let ae=0,ze=Ce.length;ae<ze;ae++)te[ae]=i.COLOR_ATTACHMENT0+ae;te.length=Ce.length,be=!0}}else te[0]!==i.BACK&&(te[0]=i.BACK,be=!0);be&&i.drawBuffers(te)}function St(N){return x!==N?(i.useProgram(N),x=N,!0):!1}let Re={[Dr]:i.FUNC_ADD,[Qp]:i.FUNC_SUBTRACT,[$p]:i.FUNC_REVERSE_SUBTRACT};Re[em]=i.MIN,Re[tm]=i.MAX;let Q={[nm]:i.ZERO,[im]:i.ONE,[rm]:i.SRC_COLOR,[kl]:i.SRC_ALPHA,[hm]:i.SRC_ALPHA_SATURATE,[lm]:i.DST_COLOR,[om]:i.DST_ALPHA,[sm]:i.ONE_MINUS_SRC_COLOR,[Gl]:i.ONE_MINUS_SRC_ALPHA,[cm]:i.ONE_MINUS_DST_COLOR,[am]:i.ONE_MINUS_DST_ALPHA,[um]:i.CONSTANT_COLOR,[dm]:i.ONE_MINUS_CONSTANT_COLOR,[fm]:i.CONSTANT_ALPHA,[pm]:i.ONE_MINUS_CONSTANT_ALPHA};function se(N,ge,te,be,Ce,ae,ze,Ne,en,Wt){if(N===Ai){g===!0&&(Be(i.BLEND),g=!1);return}if(g===!1&&(ie(i.BLEND),g=!0),N!==Jp){if(N!==m||Wt!==P){if((y!==Dr||A!==Dr)&&(i.blendEquation(i.FUNC_ADD),y=Dr,A=Dr),Wt)switch(N){case fr:i.blendFuncSeparate(i.ONE,i.ONE_MINUS_SRC_ALPHA,i.ONE,i.ONE_MINUS_SRC_ALPHA);break;case $t:i.blendFunc(i.ONE,i.ONE);break;case xd:i.blendFuncSeparate(i.ZERO,i.ONE_MINUS_SRC_COLOR,i.ZERO,i.ONE);break;case vd:i.blendFuncSeparate(i.DST_COLOR,i.ONE_MINUS_SRC_ALPHA,i.ZERO,i.ONE);break;default:et("WebGLState: Invalid blending: ",N);break}else switch(N){case fr:i.blendFuncSeparate(i.SRC_ALPHA,i.ONE_MINUS_SRC_ALPHA,i.ONE,i.ONE_MINUS_SRC_ALPHA);break;case $t:i.blendFuncSeparate(i.SRC_ALPHA,i.ONE,i.ONE,i.ONE);break;case xd:et("WebGLState: SubtractiveBlending requires material.premultipliedAlpha = true");break;case vd:et("WebGLState: MultiplyBlending requires material.premultipliedAlpha = true");break;default:et("WebGLState: Invalid blending: ",N);break}S=null,v=null,T=null,R=null,b.set(0,0,0),w=0,m=N,P=Wt}return}Ce=Ce||ge,ae=ae||te,ze=ze||be,(ge!==y||Ce!==A)&&(i.blendEquationSeparate(Re[ge],Re[Ce]),y=ge,A=Ce),(te!==S||be!==v||ae!==T||ze!==R)&&(i.blendFuncSeparate(Q[te],Q[be],Q[ae],Q[ze]),S=te,v=be,T=ae,R=ze),(Ne.equals(b)===!1||en!==w)&&(i.blendColor(Ne.r,Ne.g,Ne.b,en),b.copy(Ne),w=en),m=N,P=!1}function oe(N,ge){N.side===wn?Be(i.CULL_FACE):ie(i.CULL_FACE);let te=N.side===jn;ge&&(te=!te),fe(te),N.blending===fr&&N.transparent===!1?se(Ai):se(N.blending,N.blendEquation,N.blendSrc,N.blendDst,N.blendEquationAlpha,N.blendSrcAlpha,N.blendDstAlpha,N.blendColor,N.blendAlpha,N.premultipliedAlpha),o.setFunc(N.depthFunc),o.setTest(N.depthTest),o.setMask(N.depthWrite),s.setMask(N.colorWrite);let be=N.stencilWrite;a.setTest(be),be&&(a.setMask(N.stencilWriteMask),a.setFunc(N.stencilFunc,N.stencilRef,N.stencilFuncMask),a.setOp(N.stencilFail,N.stencilZFail,N.stencilZPass)),He(N.polygonOffset,N.polygonOffsetFactor,N.polygonOffsetUnits),N.alphaToCoverage===!0?ie(i.SAMPLE_ALPHA_TO_COVERAGE):Be(i.SAMPLE_ALPHA_TO_COVERAGE)}function fe(N){L!==N&&(N?i.frontFace(i.CW):i.frontFace(i.CCW),L=N)}function xe(N){N!==qp?(ie(i.CULL_FACE),N!==O&&(N===gd?i.cullFace(i.BACK):N===Zp?i.cullFace(i.FRONT):i.cullFace(i.FRONT_AND_BACK))):Be(i.CULL_FACE),O=N}function Ye(N){N!==D&&(k&&i.lineWidth(N),D=N)}function He(N,ge,te){N?(ie(i.POLYGON_OFFSET_FILL),(U!==ge||F!==te)&&(U=ge,F=te,o.getReversed()&&(ge=-ge),i.polygonOffset(ge,te))):Be(i.POLYGON_OFFSET_FILL)}function Qe(N){N?ie(i.SCISSOR_TEST):Be(i.SCISSOR_TEST)}function rt(N){N===void 0&&(N=i.TEXTURE0+G-1),pe!==N&&(i.activeTexture(N),pe=N)}function I(N,ge,te){te===void 0&&(pe===null?te=i.TEXTURE0+G-1:te=pe);let be=ue[te];be===void 0&&(be={type:void 0,texture:void 0},ue[te]=be),(be.type!==N||be.texture!==ge)&&(pe!==te&&(i.activeTexture(te),pe=te),i.bindTexture(N,ge||$[N]),be.type=N,be.texture=ge)}function It(){let N=ue[pe];N!==void 0&&N.type!==void 0&&(i.bindTexture(N.type,null),N.type=void 0,N.texture=void 0)}function xt(){try{i.compressedTexImage2D(...arguments)}catch(N){et("WebGLState:",N)}}function C(){try{i.compressedTexImage3D(...arguments)}catch(N){et("WebGLState:",N)}}function M(){try{i.texSubImage2D(...arguments)}catch(N){et("WebGLState:",N)}}function z(){try{i.texSubImage3D(...arguments)}catch(N){et("WebGLState:",N)}}function X(){try{i.compressedTexSubImage2D(...arguments)}catch(N){et("WebGLState:",N)}}function Z(){try{i.compressedTexSubImage3D(...arguments)}catch(N){et("WebGLState:",N)}}function he(){try{i.texStorage2D(...arguments)}catch(N){et("WebGLState:",N)}}function me(){try{i.texStorage3D(...arguments)}catch(N){et("WebGLState:",N)}}function j(){try{i.texImage2D(...arguments)}catch(N){et("WebGLState:",N)}}function ne(){try{i.texImage3D(...arguments)}catch(N){et("WebGLState:",N)}}function ve(N){return d[N]!==void 0?d[N]:i.getParameter(N)}function ke(N,ge){d[N]!==ge&&(i.pixelStorei(N,ge),d[N]=ge)}function Se(N){Ft.equals(N)===!1&&(i.scissor(N.x,N.y,N.z,N.w),Ft.copy(N))}function ye(N){Ze.equals(N)===!1&&(i.viewport(N.x,N.y,N.z,N.w),Ze.copy(N))}function Ke(N,ge){let te=c.get(ge);te===void 0&&(te=new WeakMap,c.set(ge,te));let be=te.get(N);be===void 0&&(be=i.getUniformBlockIndex(ge,N.name),te.set(N,be))}function $e(N,ge){let be=c.get(ge).get(N);l.get(ge)!==be&&(i.uniformBlockBinding(ge,be,N.__bindingPointIndex),l.set(ge,be))}function ut(){i.disable(i.BLEND),i.disable(i.CULL_FACE),i.disable(i.DEPTH_TEST),i.disable(i.POLYGON_OFFSET_FILL),i.disable(i.SCISSOR_TEST),i.disable(i.STENCIL_TEST),i.disable(i.SAMPLE_ALPHA_TO_COVERAGE),i.blendEquation(i.FUNC_ADD),i.blendFunc(i.ONE,i.ZERO),i.blendFuncSeparate(i.ONE,i.ZERO,i.ONE,i.ZERO),i.blendColor(0,0,0,0),i.colorMask(!0,!0,!0,!0),i.clearColor(0,0,0,0),i.depthMask(!0),i.depthFunc(i.LESS),o.setReversed(!1),i.clearDepth(1),i.stencilMask(4294967295),i.stencilFunc(i.ALWAYS,0,4294967295),i.stencilOp(i.KEEP,i.KEEP,i.KEEP),i.clearStencil(0),i.cullFace(i.BACK),i.frontFace(i.CCW),i.polygonOffset(0,0),i.activeTexture(i.TEXTURE0),i.bindFramebuffer(i.FRAMEBUFFER,null),i.bindFramebuffer(i.DRAW_FRAMEBUFFER,null),i.bindFramebuffer(i.READ_FRAMEBUFFER,null),i.useProgram(null),i.lineWidth(1),i.scissor(0,0,i.canvas.width,i.canvas.height),i.viewport(0,0,i.canvas.width,i.canvas.height),i.pixelStorei(i.PACK_ALIGNMENT,4),i.pixelStorei(i.UNPACK_ALIGNMENT,4),i.pixelStorei(i.UNPACK_FLIP_Y_WEBGL,!1),i.pixelStorei(i.UNPACK_PREMULTIPLY_ALPHA_WEBGL,!1),i.pixelStorei(i.UNPACK_COLORSPACE_CONVERSION_WEBGL,i.BROWSER_DEFAULT_WEBGL),i.pixelStorei(i.PACK_ROW_LENGTH,0),i.pixelStorei(i.PACK_SKIP_PIXELS,0),i.pixelStorei(i.PACK_SKIP_ROWS,0),i.pixelStorei(i.UNPACK_ROW_LENGTH,0),i.pixelStorei(i.UNPACK_IMAGE_HEIGHT,0),i.pixelStorei(i.UNPACK_SKIP_PIXELS,0),i.pixelStorei(i.UNPACK_SKIP_ROWS,0),i.pixelStorei(i.UNPACK_SKIP_IMAGES,0),h={},d={},pe=null,ue={},u={},f=new WeakMap,p=[],x=null,g=!1,m=null,y=null,S=null,v=null,A=null,T=null,R=null,b=new re(0,0,0),w=0,P=!1,L=null,O=null,D=null,U=null,F=null,Ft.set(0,0,i.canvas.width,i.canvas.height),Ze.set(0,0,i.canvas.width,i.canvas.height),s.reset(),o.reset(),a.reset()}return{buffers:{color:s,depth:o,stencil:a},enable:ie,disable:Be,bindFramebuffer:je,drawBuffers:Oe,useProgram:St,setBlending:se,setMaterial:oe,setFlipSided:fe,setCullFace:xe,setLineWidth:Ye,setPolygonOffset:He,setScissorTest:Qe,activeTexture:rt,bindTexture:I,unbindTexture:It,compressedTexImage2D:xt,compressedTexImage3D:C,texImage2D:j,texImage3D:ne,pixelStorei:ke,getParameter:ve,updateUBOMapping:Ke,uniformBlockBinding:$e,texStorage2D:he,texStorage3D:me,texSubImage2D:M,texSubImage3D:z,compressedTexSubImage2D:X,compressedTexSubImage3D:Z,scissor:Se,viewport:ye,reset:ut}}function iT(i,e,t,n,r,s,o){let a=e.has("WEBGL_multisampled_render_to_texture")?e.get("WEBGL_multisampled_render_to_texture"):null,l=typeof navigator>"u"?!1:/OculusBrowser/g.test(navigator.userAgent),c=new Y,h=new WeakMap,d=new Set,u,f=new WeakMap,p=!1;try{p=typeof OffscreenCanvas<"u"&&new OffscreenCanvas(1,1).getContext("2d")!==null}catch{}function x(C,M){return p?new OffscreenCanvas(C,M):na("canvas")}function g(C,M,z){let X=1,Z=xt(C);if((Z.width>z||Z.height>z)&&(X=z/Math.max(Z.width,Z.height)),X<1)if(typeof HTMLImageElement<"u"&&C instanceof HTMLImageElement||typeof HTMLCanvasElement<"u"&&C instanceof HTMLCanvasElement||typeof ImageBitmap<"u"&&C instanceof ImageBitmap||typeof VideoFrame<"u"&&C instanceof VideoFrame){let he=Math.floor(X*Z.width),me=Math.floor(X*Z.height);u===void 0&&(u=x(he,me));let j=M?x(he,me):u;return j.width=he,j.height=me,j.getContext("2d").drawImage(C,0,0,he,me),Xe("WebGLRenderer: Texture has been resized from ("+Z.width+"x"+Z.height+") to ("+he+"x"+me+")."),j}else return"data"in C&&Xe("WebGLRenderer: Image in DataTexture is too big ("+Z.width+"x"+Z.height+")."),C;return C}function m(C){return C.generateMipmaps}function y(C){i.generateMipmap(C)}function S(C){return C.isWebGLCubeRenderTarget?i.TEXTURE_CUBE_MAP:C.isWebGL3DRenderTarget?i.TEXTURE_3D:C.isWebGLArrayRenderTarget||C.isCompressedArrayTexture?i.TEXTURE_2D_ARRAY:i.TEXTURE_2D}function v(C,M,z,X,Z,he=!1){if(C!==null){if(i[C]!==void 0)return i[C];Xe("WebGLRenderer: Attempt to use non-existing WebGL internal format '"+C+"'")}let me;X&&(me=e.get("EXT_texture_norm16"),me||Xe("WebGLRenderer: Unable to use normalized textures without EXT_texture_norm16 extension"));let j=M;if(M===i.RED&&(z===i.FLOAT&&(j=i.R32F),z===i.HALF_FLOAT&&(j=i.R16F),z===i.UNSIGNED_BYTE&&(j=i.R8),z===i.UNSIGNED_SHORT&&me&&(j=me.R16_EXT),z===i.SHORT&&me&&(j=me.R16_SNORM_EXT)),M===i.RED_INTEGER&&(z===i.UNSIGNED_BYTE&&(j=i.R8UI),z===i.UNSIGNED_SHORT&&(j=i.R16UI),z===i.UNSIGNED_INT&&(j=i.R32UI),z===i.BYTE&&(j=i.R8I),z===i.SHORT&&(j=i.R16I),z===i.INT&&(j=i.R32I)),M===i.RG&&(z===i.FLOAT&&(j=i.RG32F),z===i.HALF_FLOAT&&(j=i.RG16F),z===i.UNSIGNED_BYTE&&(j=i.RG8),z===i.UNSIGNED_SHORT&&me&&(j=me.RG16_EXT),z===i.SHORT&&me&&(j=me.RG16_SNORM_EXT)),M===i.RG_INTEGER&&(z===i.UNSIGNED_BYTE&&(j=i.RG8UI),z===i.UNSIGNED_SHORT&&(j=i.RG16UI),z===i.UNSIGNED_INT&&(j=i.RG32UI),z===i.BYTE&&(j=i.RG8I),z===i.SHORT&&(j=i.RG16I),z===i.INT&&(j=i.RG32I)),M===i.RGB_INTEGER&&(z===i.UNSIGNED_BYTE&&(j=i.RGB8UI),z===i.UNSIGNED_SHORT&&(j=i.RGB16UI),z===i.UNSIGNED_INT&&(j=i.RGB32UI),z===i.BYTE&&(j=i.RGB8I),z===i.SHORT&&(j=i.RGB16I),z===i.INT&&(j=i.RGB32I)),M===i.RGBA_INTEGER&&(z===i.UNSIGNED_BYTE&&(j=i.RGBA8UI),z===i.UNSIGNED_SHORT&&(j=i.RGBA16UI),z===i.UNSIGNED_INT&&(j=i.RGBA32UI),z===i.BYTE&&(j=i.RGBA8I),z===i.SHORT&&(j=i.RGBA16I),z===i.INT&&(j=i.RGBA32I)),M===i.RGB&&(z===i.UNSIGNED_SHORT&&me&&(j=me.RGB16_EXT),z===i.SHORT&&me&&(j=me.RGB16_SNORM_EXT),z===i.UNSIGNED_INT_5_9_9_9_REV&&(j=i.RGB9_E5),z===i.UNSIGNED_INT_10F_11F_11F_REV&&(j=i.R11F_G11F_B10F)),M===i.RGBA){let ne=he?ta:Mt.getTransfer(Z);z===i.FLOAT&&(j=i.RGBA32F),z===i.HALF_FLOAT&&(j=i.RGBA16F),z===i.UNSIGNED_BYTE&&(j=ne===Lt?i.SRGB8_ALPHA8:i.RGBA8),z===i.UNSIGNED_SHORT&&me&&(j=me.RGBA16_EXT),z===i.SHORT&&me&&(j=me.RGBA16_SNORM_EXT),z===i.UNSIGNED_SHORT_4_4_4_4&&(j=i.RGBA4),z===i.UNSIGNED_SHORT_5_5_5_1&&(j=i.RGB5_A1)}return(j===i.R16F||j===i.R32F||j===i.RG16F||j===i.RG32F||j===i.RGBA16F||j===i.RGBA32F)&&e.get("EXT_color_buffer_float"),j}function A(C,M){let z;return C?M===null||M===vi||M===fo?z=i.DEPTH24_STENCIL8:M===Ri?z=i.DEPTH32F_STENCIL8:M===uo&&(z=i.DEPTH24_STENCIL8,Xe("DepthTexture: 16 bit depth attachment is not supported with stencil. Using 24-bit attachment.")):M===null||M===vi||M===fo?z=i.DEPTH_COMPONENT24:M===Ri?z=i.DEPTH_COMPONENT32F:M===uo&&(z=i.DEPTH_COMPONENT16),z}function T(C,M){return m(C)===!0||C.isFramebufferTexture&&C.minFilter!==Zt&&C.minFilter!==xn?Math.log2(Math.max(M.width,M.height))+1:C.mipmaps!==void 0&&C.mipmaps.length>0?C.mipmaps.length:C.isCompressedTexture&&Array.isArray(C.image)?M.mipmaps.length:1}function R(C){let M=C.target;M.removeEventListener("dispose",R),w(M),M.isVideoTexture&&h.delete(M),M.isHTMLTexture&&d.delete(M)}function b(C){let M=C.target;M.removeEventListener("dispose",b),L(M)}function w(C){let M=n.get(C);if(M.__webglInit===void 0)return;let z=C.source,X=f.get(z);if(X){let Z=X[M.__cacheKey];Z.usedTimes--,Z.usedTimes===0&&P(C),Object.keys(X).length===0&&f.delete(z)}n.remove(C)}function P(C){let M=n.get(C);i.deleteTexture(M.__webglTexture);let z=C.source,X=f.get(z);delete X[M.__cacheKey],o.memory.textures--}function L(C){let M=n.get(C);if(C.depthTexture&&(C.depthTexture.dispose(),n.remove(C.depthTexture)),C.isWebGLCubeRenderTarget)for(let X=0;X<6;X++){if(Array.isArray(M.__webglFramebuffer[X]))for(let Z=0;Z<M.__webglFramebuffer[X].length;Z++)i.deleteFramebuffer(M.__webglFramebuffer[X][Z]);else i.deleteFramebuffer(M.__webglFramebuffer[X]);M.__webglDepthbuffer&&i.deleteRenderbuffer(M.__webglDepthbuffer[X])}else{if(Array.isArray(M.__webglFramebuffer))for(let X=0;X<M.__webglFramebuffer.length;X++)i.deleteFramebuffer(M.__webglFramebuffer[X]);else i.deleteFramebuffer(M.__webglFramebuffer);if(M.__webglDepthbuffer&&i.deleteRenderbuffer(M.__webglDepthbuffer),M.__webglMultisampledFramebuffer&&i.deleteFramebuffer(M.__webglMultisampledFramebuffer),M.__webglColorRenderbuffer)for(let X=0;X<M.__webglColorRenderbuffer.length;X++)M.__webglColorRenderbuffer[X]&&i.deleteRenderbuffer(M.__webglColorRenderbuffer[X]);M.__webglDepthRenderbuffer&&i.deleteRenderbuffer(M.__webglDepthRenderbuffer)}let z=C.textures;for(let X=0,Z=z.length;X<Z;X++){let he=n.get(z[X]);he.__webglTexture&&(i.deleteTexture(he.__webglTexture),o.memory.textures--),n.remove(z[X])}n.remove(C)}let O=0;function D(){O=0}function U(){return O}function F(C){O=C}function G(){let C=O;return C>=r.maxTextures&&Xe("WebGLTextures: Trying to use "+C+" texture units while this GPU supports only "+r.maxTextures),O+=1,C}function k(C){let M=[];return M.push(C.wrapS),M.push(C.wrapT),M.push(C.wrapR||0),M.push(C.magFilter),M.push(C.minFilter),M.push(C.anisotropy),M.push(C.internalFormat),M.push(C.format),M.push(C.type),M.push(C.generateMipmaps),M.push(C.premultiplyAlpha),M.push(C.flipY),M.push(C.unpackAlignment),M.push(C.colorSpace),M.join()}function ee(C,M){let z=n.get(C);if(C.isVideoTexture&&I(C),C.isRenderTargetTexture===!1&&C.isExternalTexture!==!0&&C.version>0&&z.__version!==C.version){let X=C.image;if(X===null)Xe("WebGLRenderer: Texture marked for update but no image data found.");else if(X.complete===!1)Xe("WebGLRenderer: Texture marked for update but image is incomplete");else{Be(z,C,M);return}}else C.isExternalTexture&&(z.__webglTexture=C.sourceTexture?C.sourceTexture:null);t.bindTexture(i.TEXTURE_2D,z.__webglTexture,i.TEXTURE0+M)}function K(C,M){let z=n.get(C);if(C.isRenderTargetTexture===!1&&C.version>0&&z.__version!==C.version){Be(z,C,M);return}else C.isExternalTexture&&(z.__webglTexture=C.sourceTexture?C.sourceTexture:null);t.bindTexture(i.TEXTURE_2D_ARRAY,z.__webglTexture,i.TEXTURE0+M)}function pe(C,M){let z=n.get(C);if(C.isRenderTargetTexture===!1&&C.version>0&&z.__version!==C.version){Be(z,C,M);return}t.bindTexture(i.TEXTURE_3D,z.__webglTexture,i.TEXTURE0+M)}function ue(C,M){let z=n.get(C);if(C.isCubeDepthTexture!==!0&&C.version>0&&z.__version!==C.version){je(z,C,M);return}t.bindTexture(i.TEXTURE_CUBE_MAP,z.__webglTexture,i.TEXTURE0+M)}let Te={[jl]:i.REPEAT,[Ti]:i.CLAMP_TO_EDGE,[Jl]:i.MIRRORED_REPEAT},ht={[Zt]:i.NEAREST,[xm]:i.NEAREST_MIPMAP_NEAREST,[Ra]:i.NEAREST_MIPMAP_LINEAR,[xn]:i.LINEAR,[Pc]:i.LINEAR_MIPMAP_NEAREST,[er]:i.LINEAR_MIPMAP_LINEAR},Ft={[bm]:i.NEVER,[Tm]:i.ALWAYS,[Mm]:i.LESS,[ph]:i.LEQUAL,[Sm]:i.EQUAL,[mh]:i.GEQUAL,[Em]:i.GREATER,[_m]:i.NOTEQUAL};function Ze(C,M){if(M.type===Ri&&e.has("OES_texture_float_linear")===!1&&(M.magFilter===xn||M.magFilter===Pc||M.magFilter===Ra||M.magFilter===er||M.minFilter===xn||M.minFilter===Pc||M.minFilter===Ra||M.minFilter===er)&&Xe("WebGLRenderer: Unable to use linear filtering with floating point textures. OES_texture_float_linear not supported on this device."),i.texParameteri(C,i.TEXTURE_WRAP_S,Te[M.wrapS]),i.texParameteri(C,i.TEXTURE_WRAP_T,Te[M.wrapT]),(C===i.TEXTURE_3D||C===i.TEXTURE_2D_ARRAY)&&i.texParameteri(C,i.TEXTURE_WRAP_R,Te[M.wrapR]),i.texParameteri(C,i.TEXTURE_MAG_FILTER,ht[M.magFilter]),i.texParameteri(C,i.TEXTURE_MIN_FILTER,ht[M.minFilter]),M.compareFunction&&(i.texParameteri(C,i.TEXTURE_COMPARE_MODE,i.COMPARE_REF_TO_TEXTURE),i.texParameteri(C,i.TEXTURE_COMPARE_FUNC,Ft[M.compareFunction])),e.has("EXT_texture_filter_anisotropic")===!0){if(M.magFilter===Zt||M.minFilter!==Ra&&M.minFilter!==er||M.type===Ri&&e.has("OES_texture_float_linear")===!1)return;if(M.anisotropy>1||n.get(M).__currentAnisotropy){let z=e.get("EXT_texture_filter_anisotropic");i.texParameterf(C,z.TEXTURE_MAX_ANISOTROPY_EXT,Math.min(M.anisotropy,r.getMaxAnisotropy())),n.get(M).__currentAnisotropy=M.anisotropy}}}function J(C,M){let z=!1;C.__webglInit===void 0&&(C.__webglInit=!0,M.addEventListener("dispose",R));let X=M.source,Z=f.get(X);Z===void 0&&(Z={},f.set(X,Z));let he=k(M);if(he!==C.__cacheKey){Z[he]===void 0&&(Z[he]={texture:i.createTexture(),usedTimes:0},o.memory.textures++,z=!0),Z[he].usedTimes++;let me=Z[C.__cacheKey];me!==void 0&&(Z[C.__cacheKey].usedTimes--,me.usedTimes===0&&P(M)),C.__cacheKey=he,C.__webglTexture=Z[he].texture}return z}function $(C,M,z){return Math.floor(Math.floor(C/z)/M)}function ie(C,M,z,X){let he=C.updateRanges;if(he.length===0)t.texSubImage2D(i.TEXTURE_2D,0,0,0,M.width,M.height,z,X,M.data);else{he.sort((ke,Se)=>ke.start-Se.start);let me=0;for(let ke=1;ke<he.length;ke++){let Se=he[me],ye=he[ke],Ke=Se.start+Se.count,$e=$(ye.start,M.width,4),ut=$(Se.start,M.width,4);ye.start<=Ke+1&&$e===ut&&$(ye.start+ye.count-1,M.width,4)===$e?Se.count=Math.max(Se.count,ye.start+ye.count-Se.start):(++me,he[me]=ye)}he.length=me+1;let j=t.getParameter(i.UNPACK_ROW_LENGTH),ne=t.getParameter(i.UNPACK_SKIP_PIXELS),ve=t.getParameter(i.UNPACK_SKIP_ROWS);t.pixelStorei(i.UNPACK_ROW_LENGTH,M.width);for(let ke=0,Se=he.length;ke<Se;ke++){let ye=he[ke],Ke=Math.floor(ye.start/4),$e=Math.ceil(ye.count/4),ut=Ke%M.width,N=Math.floor(Ke/M.width),ge=$e,te=1;t.pixelStorei(i.UNPACK_SKIP_PIXELS,ut),t.pixelStorei(i.UNPACK_SKIP_ROWS,N),t.texSubImage2D(i.TEXTURE_2D,0,ut,N,ge,te,z,X,M.data)}C.clearUpdateRanges(),t.pixelStorei(i.UNPACK_ROW_LENGTH,j),t.pixelStorei(i.UNPACK_SKIP_PIXELS,ne),t.pixelStorei(i.UNPACK_SKIP_ROWS,ve)}}function Be(C,M,z){let X=i.TEXTURE_2D;(M.isDataArrayTexture||M.isCompressedArrayTexture)&&(X=i.TEXTURE_2D_ARRAY),M.isData3DTexture&&(X=i.TEXTURE_3D);let Z=J(C,M),he=M.source;t.bindTexture(X,C.__webglTexture,i.TEXTURE0+z);let me=n.get(he);if(he.version!==me.__version||Z===!0){if(t.activeTexture(i.TEXTURE0+z),(typeof ImageBitmap<"u"&&M.image instanceof ImageBitmap)===!1){let te=Mt.getPrimaries(Mt.workingColorSpace),be=M.colorSpace===In?null:Mt.getPrimaries(M.colorSpace),Ce=M.colorSpace===In||te===be?i.NONE:i.BROWSER_DEFAULT_WEBGL;t.pixelStorei(i.UNPACK_FLIP_Y_WEBGL,M.flipY),t.pixelStorei(i.UNPACK_PREMULTIPLY_ALPHA_WEBGL,M.premultiplyAlpha),t.pixelStorei(i.UNPACK_COLORSPACE_CONVERSION_WEBGL,Ce)}t.pixelStorei(i.UNPACK_ALIGNMENT,M.unpackAlignment);let ne=g(M.image,!1,r.maxTextureSize);ne=It(M,ne);let ve=s.convert(M.format,M.colorSpace),ke=s.convert(M.type),Se=v(M.internalFormat,ve,ke,M.normalized,M.colorSpace,M.isVideoTexture);Ze(X,M);let ye,Ke=M.mipmaps,$e=M.isVideoTexture!==!0,ut=me.__version===void 0||Z===!0,N=he.dataReady,ge=T(M,ne);if(M.isDepthTexture)Se=A(M.format===Yr,M.type),ut&&($e?t.texStorage2D(i.TEXTURE_2D,1,Se,ne.width,ne.height):t.texImage2D(i.TEXTURE_2D,0,Se,ne.width,ne.height,0,ve,ke,null));else if(M.isDataTexture)if(Ke.length>0){$e&&ut&&t.texStorage2D(i.TEXTURE_2D,ge,Se,Ke[0].width,Ke[0].height);for(let te=0,be=Ke.length;te<be;te++)ye=Ke[te],$e?N&&t.texSubImage2D(i.TEXTURE_2D,te,0,0,ye.width,ye.height,ve,ke,ye.data):t.texImage2D(i.TEXTURE_2D,te,Se,ye.width,ye.height,0,ve,ke,ye.data);M.generateMipmaps=!1}else $e?(ut&&t.texStorage2D(i.TEXTURE_2D,ge,Se,ne.width,ne.height),N&&ie(M,ne,ve,ke)):t.texImage2D(i.TEXTURE_2D,0,Se,ne.width,ne.height,0,ve,ke,ne.data);else if(M.isCompressedTexture)if(M.isCompressedArrayTexture){$e&&ut&&t.texStorage3D(i.TEXTURE_2D_ARRAY,ge,Se,Ke[0].width,Ke[0].height,ne.depth);for(let te=0,be=Ke.length;te<be;te++)if(ye=Ke[te],M.format!==Ci)if(ve!==null)if($e){if(N)if(M.layerUpdates.size>0){let Ce=kd(ye.width,ye.height,M.format,M.type);for(let ae of M.layerUpdates){let ze=ye.data.subarray(ae*Ce/ye.data.BYTES_PER_ELEMENT,(ae+1)*Ce/ye.data.BYTES_PER_ELEMENT);t.compressedTexSubImage3D(i.TEXTURE_2D_ARRAY,te,0,0,ae,ye.width,ye.height,1,ve,ze)}M.clearLayerUpdates()}else t.compressedTexSubImage3D(i.TEXTURE_2D_ARRAY,te,0,0,0,ye.width,ye.height,ne.depth,ve,ye.data)}else t.compressedTexImage3D(i.TEXTURE_2D_ARRAY,te,Se,ye.width,ye.height,ne.depth,0,ye.data,0,0);else Xe("WebGLRenderer: Attempt to load unsupported compressed texture format in .uploadTexture()");else $e?N&&t.texSubImage3D(i.TEXTURE_2D_ARRAY,te,0,0,0,ye.width,ye.height,ne.depth,ve,ke,ye.data):t.texImage3D(i.TEXTURE_2D_ARRAY,te,Se,ye.width,ye.height,ne.depth,0,ve,ke,ye.data)}else{$e&&ut&&t.texStorage2D(i.TEXTURE_2D,ge,Se,Ke[0].width,Ke[0].height);for(let te=0,be=Ke.length;te<be;te++)ye=Ke[te],M.format!==Ci?ve!==null?$e?N&&t.compressedTexSubImage2D(i.TEXTURE_2D,te,0,0,ye.width,ye.height,ve,ye.data):t.compressedTexImage2D(i.TEXTURE_2D,te,Se,ye.width,ye.height,0,ye.data):Xe("WebGLRenderer: Attempt to load unsupported compressed texture format in .uploadTexture()"):$e?N&&t.texSubImage2D(i.TEXTURE_2D,te,0,0,ye.width,ye.height,ve,ke,ye.data):t.texImage2D(i.TEXTURE_2D,te,Se,ye.width,ye.height,0,ve,ke,ye.data)}else if(M.isDataArrayTexture)if($e){if(ut&&t.texStorage3D(i.TEXTURE_2D_ARRAY,ge,Se,ne.width,ne.height,ne.depth),N)if(M.layerUpdates.size>0){let te=kd(ne.width,ne.height,M.format,M.type);for(let be of M.layerUpdates){let Ce=ne.data.subarray(be*te/ne.data.BYTES_PER_ELEMENT,(be+1)*te/ne.data.BYTES_PER_ELEMENT);t.texSubImage3D(i.TEXTURE_2D_ARRAY,0,0,0,be,ne.width,ne.height,1,ve,ke,Ce)}M.clearLayerUpdates()}else t.texSubImage3D(i.TEXTURE_2D_ARRAY,0,0,0,0,ne.width,ne.height,ne.depth,ve,ke,ne.data)}else t.texImage3D(i.TEXTURE_2D_ARRAY,0,Se,ne.width,ne.height,ne.depth,0,ve,ke,ne.data);else if(M.isData3DTexture)$e?(ut&&t.texStorage3D(i.TEXTURE_3D,ge,Se,ne.width,ne.height,ne.depth),N&&t.texSubImage3D(i.TEXTURE_3D,0,0,0,0,ne.width,ne.height,ne.depth,ve,ke,ne.data)):t.texImage3D(i.TEXTURE_3D,0,Se,ne.width,ne.height,ne.depth,0,ve,ke,ne.data);else if(M.isFramebufferTexture){if(ut)if($e)t.texStorage2D(i.TEXTURE_2D,ge,Se,ne.width,ne.height);else{let te=ne.width,be=ne.height;for(let Ce=0;Ce<ge;Ce++)t.texImage2D(i.TEXTURE_2D,Ce,Se,te,be,0,ve,ke,null),te>>=1,be>>=1}}else if(M.isHTMLTexture){if("texElementImage2D"in i){let te=i.canvas;if(te.hasAttribute("layoutsubtree")||te.setAttribute("layoutsubtree","true"),ne.parentNode!==te){te.appendChild(ne),d.add(M),te.onpaint=be=>{let Ce=be.changedElements;for(let ae of d)Ce.includes(ae.image)&&(ae.needsUpdate=!0)},te.requestPaint();return}if(i.texElementImage2D.length===3)i.texElementImage2D(i.TEXTURE_2D,i.RGBA8,ne);else{let Ce=i.RGBA,ae=i.RGBA,ze=i.UNSIGNED_BYTE;i.texElementImage2D(i.TEXTURE_2D,0,Ce,ae,ze,ne)}i.texParameteri(i.TEXTURE_2D,i.TEXTURE_MIN_FILTER,i.LINEAR),i.texParameteri(i.TEXTURE_2D,i.TEXTURE_WRAP_S,i.CLAMP_TO_EDGE),i.texParameteri(i.TEXTURE_2D,i.TEXTURE_WRAP_T,i.CLAMP_TO_EDGE)}}else if(Ke.length>0){if($e&&ut){let te=xt(Ke[0]);t.texStorage2D(i.TEXTURE_2D,ge,Se,te.width,te.height)}for(let te=0,be=Ke.length;te<be;te++)ye=Ke[te],$e?N&&t.texSubImage2D(i.TEXTURE_2D,te,0,0,ve,ke,ye):t.texImage2D(i.TEXTURE_2D,te,Se,ve,ke,ye);M.generateMipmaps=!1}else if($e){if(ut){let te=xt(ne);t.texStorage2D(i.TEXTURE_2D,ge,Se,te.width,te.height)}N&&t.texSubImage2D(i.TEXTURE_2D,0,0,0,ve,ke,ne)}else t.texImage2D(i.TEXTURE_2D,0,Se,ve,ke,ne);m(M)&&y(X),me.__version=he.version,M.onUpdate&&M.onUpdate(M)}C.__version=M.version}function je(C,M,z){if(M.image.length!==6)return;let X=J(C,M),Z=M.source;t.bindTexture(i.TEXTURE_CUBE_MAP,C.__webglTexture,i.TEXTURE0+z);let he=n.get(Z);if(Z.version!==he.__version||X===!0){t.activeTexture(i.TEXTURE0+z);let me=Mt.getPrimaries(Mt.workingColorSpace),j=M.colorSpace===In?null:Mt.getPrimaries(M.colorSpace),ne=M.colorSpace===In||me===j?i.NONE:i.BROWSER_DEFAULT_WEBGL;t.pixelStorei(i.UNPACK_FLIP_Y_WEBGL,M.flipY),t.pixelStorei(i.UNPACK_PREMULTIPLY_ALPHA_WEBGL,M.premultiplyAlpha),t.pixelStorei(i.UNPACK_ALIGNMENT,M.unpackAlignment),t.pixelStorei(i.UNPACK_COLORSPACE_CONVERSION_WEBGL,ne);let ve=M.isCompressedTexture||M.image[0].isCompressedTexture,ke=M.image[0]&&M.image[0].isDataTexture,Se=[];for(let ae=0;ae<6;ae++)!ve&&!ke?Se[ae]=g(M.image[ae],!0,r.maxCubemapSize):Se[ae]=ke?M.image[ae].image:M.image[ae],Se[ae]=It(M,Se[ae]);let ye=Se[0],Ke=s.convert(M.format,M.colorSpace),$e=s.convert(M.type),ut=v(M.internalFormat,Ke,$e,M.normalized,M.colorSpace),N=M.isVideoTexture!==!0,ge=he.__version===void 0||X===!0,te=Z.dataReady,be=T(M,ye);Ze(i.TEXTURE_CUBE_MAP,M);let Ce;if(ve){N&&ge&&t.texStorage2D(i.TEXTURE_CUBE_MAP,be,ut,ye.width,ye.height);for(let ae=0;ae<6;ae++){Ce=Se[ae].mipmaps;for(let ze=0;ze<Ce.length;ze++){let Ne=Ce[ze];M.format!==Ci?Ke!==null?N?te&&t.compressedTexSubImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+ae,ze,0,0,Ne.width,Ne.height,Ke,Ne.data):t.compressedTexImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+ae,ze,ut,Ne.width,Ne.height,0,Ne.data):Xe("WebGLRenderer: Attempt to load unsupported compressed texture format in .setTextureCube()"):N?te&&t.texSubImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+ae,ze,0,0,Ne.width,Ne.height,Ke,$e,Ne.data):t.texImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+ae,ze,ut,Ne.width,Ne.height,0,Ke,$e,Ne.data)}}}else{if(Ce=M.mipmaps,N&&ge){Ce.length>0&&be++;let ae=xt(Se[0]);t.texStorage2D(i.TEXTURE_CUBE_MAP,be,ut,ae.width,ae.height)}for(let ae=0;ae<6;ae++)if(ke){N?te&&t.texSubImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+ae,0,0,0,Se[ae].width,Se[ae].height,Ke,$e,Se[ae].data):t.texImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+ae,0,ut,Se[ae].width,Se[ae].height,0,Ke,$e,Se[ae].data);for(let ze=0;ze<Ce.length;ze++){let en=Ce[ze].image[ae].image;N?te&&t.texSubImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+ae,ze+1,0,0,en.width,en.height,Ke,$e,en.data):t.texImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+ae,ze+1,ut,en.width,en.height,0,Ke,$e,en.data)}}else{N?te&&t.texSubImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+ae,0,0,0,Ke,$e,Se[ae]):t.texImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+ae,0,ut,Ke,$e,Se[ae]);for(let ze=0;ze<Ce.length;ze++){let Ne=Ce[ze];N?te&&t.texSubImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+ae,ze+1,0,0,Ke,$e,Ne.image[ae]):t.texImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+ae,ze+1,ut,Ke,$e,Ne.image[ae])}}}m(M)&&y(i.TEXTURE_CUBE_MAP),he.__version=Z.version,M.onUpdate&&M.onUpdate(M)}C.__version=M.version}function Oe(C,M,z,X,Z,he){let me=s.convert(z.format,z.colorSpace),j=s.convert(z.type),ne=v(z.internalFormat,me,j,z.normalized,z.colorSpace),ve=n.get(M),ke=n.get(z);if(ke.__renderTarget=M,!ve.__hasExternalTextures){let Se=Math.max(1,M.width>>he),ye=Math.max(1,M.height>>he);Z===i.TEXTURE_3D||Z===i.TEXTURE_2D_ARRAY?t.texImage3D(Z,he,ne,Se,ye,M.depth,0,me,j,null):t.texImage2D(Z,he,ne,Se,ye,0,me,j,null)}t.bindFramebuffer(i.FRAMEBUFFER,C),rt(M)?a.framebufferTexture2DMultisampleEXT(i.FRAMEBUFFER,X,Z,ke.__webglTexture,0,Qe(M)):(Z===i.TEXTURE_2D||Z>=i.TEXTURE_CUBE_MAP_POSITIVE_X&&Z<=i.TEXTURE_CUBE_MAP_NEGATIVE_Z)&&i.framebufferTexture2D(i.FRAMEBUFFER,X,Z,ke.__webglTexture,he),t.bindFramebuffer(i.FRAMEBUFFER,null)}function St(C,M,z){if(i.bindRenderbuffer(i.RENDERBUFFER,C),M.depthBuffer){let X=M.depthTexture,Z=X&&X.isDepthTexture?X.type:null,he=A(M.stencilBuffer,Z),me=M.stencilBuffer?i.DEPTH_STENCIL_ATTACHMENT:i.DEPTH_ATTACHMENT;rt(M)?a.renderbufferStorageMultisampleEXT(i.RENDERBUFFER,Qe(M),he,M.width,M.height):z?i.renderbufferStorageMultisample(i.RENDERBUFFER,Qe(M),he,M.width,M.height):i.renderbufferStorage(i.RENDERBUFFER,he,M.width,M.height),i.framebufferRenderbuffer(i.FRAMEBUFFER,me,i.RENDERBUFFER,C)}else{let X=M.textures;for(let Z=0;Z<X.length;Z++){let he=X[Z],me=s.convert(he.format,he.colorSpace),j=s.convert(he.type),ne=v(he.internalFormat,me,j,he.normalized,he.colorSpace);rt(M)?a.renderbufferStorageMultisampleEXT(i.RENDERBUFFER,Qe(M),ne,M.width,M.height):z?i.renderbufferStorageMultisample(i.RENDERBUFFER,Qe(M),ne,M.width,M.height):i.renderbufferStorage(i.RENDERBUFFER,ne,M.width,M.height)}}i.bindRenderbuffer(i.RENDERBUFFER,null)}function Re(C,M,z){let X=M.isWebGLCubeRenderTarget===!0;if(t.bindFramebuffer(i.FRAMEBUFFER,C),!(M.depthTexture&&M.depthTexture.isDepthTexture))throw new Error("THREE.WebGLTextures: renderTarget.depthTexture must be an instance of THREE.DepthTexture.");let Z=n.get(M.depthTexture);if(Z.__renderTarget=M,(!Z.__webglTexture||M.depthTexture.image.width!==M.width||M.depthTexture.image.height!==M.height)&&(M.depthTexture.image.width=M.width,M.depthTexture.image.height=M.height,M.depthTexture.needsUpdate=!0),X){if(Z.__webglInit===void 0&&(Z.__webglInit=!0,M.depthTexture.addEventListener("dispose",R)),Z.__webglTexture===void 0){Z.__webglTexture=i.createTexture(),t.bindTexture(i.TEXTURE_CUBE_MAP,Z.__webglTexture),Ze(i.TEXTURE_CUBE_MAP,M.depthTexture);let ve=s.convert(M.depthTexture.format),ke=s.convert(M.depthTexture.type),Se;M.depthTexture.format===Qi?Se=i.DEPTH_COMPONENT24:M.depthTexture.format===Yr&&(Se=i.DEPTH24_STENCIL8);for(let ye=0;ye<6;ye++)i.texImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+ye,0,Se,M.width,M.height,0,ve,ke,null)}}else ee(M.depthTexture,0);let he=Z.__webglTexture,me=Qe(M),j=X?i.TEXTURE_CUBE_MAP_POSITIVE_X+z:i.TEXTURE_2D,ne=M.depthTexture.format===Yr?i.DEPTH_STENCIL_ATTACHMENT:i.DEPTH_ATTACHMENT;if(M.depthTexture.format===Qi)rt(M)?a.framebufferTexture2DMultisampleEXT(i.FRAMEBUFFER,ne,j,he,0,me):i.framebufferTexture2D(i.FRAMEBUFFER,ne,j,he,0);else if(M.depthTexture.format===Yr)rt(M)?a.framebufferTexture2DMultisampleEXT(i.FRAMEBUFFER,ne,j,he,0,me):i.framebufferTexture2D(i.FRAMEBUFFER,ne,j,he,0);else throw new Error("THREE.WebGLTextures: Unknown depthTexture format.")}function Q(C){let M=n.get(C),z=C.isWebGLCubeRenderTarget===!0;if(M.__boundDepthTexture!==C.depthTexture){let X=C.depthTexture;if(M.__depthDisposeCallback&&M.__depthDisposeCallback(),X){let Z=()=>{delete M.__boundDepthTexture,delete M.__depthDisposeCallback,X.removeEventListener("dispose",Z)};X.addEventListener("dispose",Z),M.__depthDisposeCallback=Z}M.__boundDepthTexture=X}if(C.depthTexture&&!M.__autoAllocateDepthBuffer)if(z)for(let X=0;X<6;X++)Re(M.__webglFramebuffer[X],C,X);else{let X=C.texture.mipmaps;X&&X.length>0?Re(M.__webglFramebuffer[0],C,0):Re(M.__webglFramebuffer,C,0)}else if(z){M.__webglDepthbuffer=[];for(let X=0;X<6;X++)if(t.bindFramebuffer(i.FRAMEBUFFER,M.__webglFramebuffer[X]),M.__webglDepthbuffer[X]===void 0)M.__webglDepthbuffer[X]=i.createRenderbuffer(),St(M.__webglDepthbuffer[X],C,!1);else{let Z=C.stencilBuffer?i.DEPTH_STENCIL_ATTACHMENT:i.DEPTH_ATTACHMENT,he=M.__webglDepthbuffer[X];i.bindRenderbuffer(i.RENDERBUFFER,he),i.framebufferRenderbuffer(i.FRAMEBUFFER,Z,i.RENDERBUFFER,he)}}else{let X=C.texture.mipmaps;if(X&&X.length>0?t.bindFramebuffer(i.FRAMEBUFFER,M.__webglFramebuffer[0]):t.bindFramebuffer(i.FRAMEBUFFER,M.__webglFramebuffer),M.__webglDepthbuffer===void 0)M.__webglDepthbuffer=i.createRenderbuffer(),St(M.__webglDepthbuffer,C,!1);else{let Z=C.stencilBuffer?i.DEPTH_STENCIL_ATTACHMENT:i.DEPTH_ATTACHMENT,he=M.__webglDepthbuffer;i.bindRenderbuffer(i.RENDERBUFFER,he),i.framebufferRenderbuffer(i.FRAMEBUFFER,Z,i.RENDERBUFFER,he)}}t.bindFramebuffer(i.FRAMEBUFFER,null)}function se(C,M,z){let X=n.get(C);M!==void 0&&Oe(X.__webglFramebuffer,C,C.texture,i.COLOR_ATTACHMENT0,i.TEXTURE_2D,0),z!==void 0&&Q(C)}function oe(C){let M=C.texture,z=n.get(C),X=n.get(M);C.addEventListener("dispose",b);let Z=C.textures,he=C.isWebGLCubeRenderTarget===!0,me=Z.length>1;if(me||(X.__webglTexture===void 0&&(X.__webglTexture=i.createTexture()),X.__version=M.version,o.memory.textures++),he){z.__webglFramebuffer=[];for(let j=0;j<6;j++)if(M.mipmaps&&M.mipmaps.length>0){z.__webglFramebuffer[j]=[];for(let ne=0;ne<M.mipmaps.length;ne++)z.__webglFramebuffer[j][ne]=i.createFramebuffer()}else z.__webglFramebuffer[j]=i.createFramebuffer()}else{if(M.mipmaps&&M.mipmaps.length>0){z.__webglFramebuffer=[];for(let j=0;j<M.mipmaps.length;j++)z.__webglFramebuffer[j]=i.createFramebuffer()}else z.__webglFramebuffer=i.createFramebuffer();if(me)for(let j=0,ne=Z.length;j<ne;j++){let ve=n.get(Z[j]);ve.__webglTexture===void 0&&(ve.__webglTexture=i.createTexture(),o.memory.textures++)}if(C.samples>0&&rt(C)===!1){z.__webglMultisampledFramebuffer=i.createFramebuffer(),z.__webglColorRenderbuffer=[],t.bindFramebuffer(i.FRAMEBUFFER,z.__webglMultisampledFramebuffer);for(let j=0;j<Z.length;j++){let ne=Z[j];z.__webglColorRenderbuffer[j]=i.createRenderbuffer(),i.bindRenderbuffer(i.RENDERBUFFER,z.__webglColorRenderbuffer[j]);let ve=s.convert(ne.format,ne.colorSpace),ke=s.convert(ne.type),Se=v(ne.internalFormat,ve,ke,ne.normalized,ne.colorSpace,C.isXRRenderTarget===!0),ye=Qe(C);i.renderbufferStorageMultisample(i.RENDERBUFFER,ye,Se,C.width,C.height),i.framebufferRenderbuffer(i.FRAMEBUFFER,i.COLOR_ATTACHMENT0+j,i.RENDERBUFFER,z.__webglColorRenderbuffer[j])}i.bindRenderbuffer(i.RENDERBUFFER,null),C.depthBuffer&&(z.__webglDepthRenderbuffer=i.createRenderbuffer(),St(z.__webglDepthRenderbuffer,C,!0)),t.bindFramebuffer(i.FRAMEBUFFER,null)}}if(he){t.bindTexture(i.TEXTURE_CUBE_MAP,X.__webglTexture),Ze(i.TEXTURE_CUBE_MAP,M);for(let j=0;j<6;j++)if(M.mipmaps&&M.mipmaps.length>0)for(let ne=0;ne<M.mipmaps.length;ne++)Oe(z.__webglFramebuffer[j][ne],C,M,i.COLOR_ATTACHMENT0,i.TEXTURE_CUBE_MAP_POSITIVE_X+j,ne);else Oe(z.__webglFramebuffer[j],C,M,i.COLOR_ATTACHMENT0,i.TEXTURE_CUBE_MAP_POSITIVE_X+j,0);m(M)&&y(i.TEXTURE_CUBE_MAP),t.unbindTexture()}else if(me){for(let j=0,ne=Z.length;j<ne;j++){let ve=Z[j],ke=n.get(ve),Se=i.TEXTURE_2D;(C.isWebGL3DRenderTarget||C.isWebGLArrayRenderTarget)&&(Se=C.isWebGL3DRenderTarget?i.TEXTURE_3D:i.TEXTURE_2D_ARRAY),t.bindTexture(Se,ke.__webglTexture),Ze(Se,ve),Oe(z.__webglFramebuffer,C,ve,i.COLOR_ATTACHMENT0+j,Se,0),m(ve)&&y(Se)}t.unbindTexture()}else{let j=i.TEXTURE_2D;if((C.isWebGL3DRenderTarget||C.isWebGLArrayRenderTarget)&&(j=C.isWebGL3DRenderTarget?i.TEXTURE_3D:i.TEXTURE_2D_ARRAY),t.bindTexture(j,X.__webglTexture),Ze(j,M),M.mipmaps&&M.mipmaps.length>0)for(let ne=0;ne<M.mipmaps.length;ne++)Oe(z.__webglFramebuffer[ne],C,M,i.COLOR_ATTACHMENT0,j,ne);else Oe(z.__webglFramebuffer,C,M,i.COLOR_ATTACHMENT0,j,0);m(M)&&y(j),t.unbindTexture()}C.depthBuffer&&Q(C)}function fe(C){let M=C.textures;for(let z=0,X=M.length;z<X;z++){let Z=M[z];if(m(Z)){let he=S(C),me=n.get(Z).__webglTexture;t.bindTexture(he,me),y(he),t.unbindTexture()}}}let xe=[],Ye=[];function He(C){if(C.samples>0){if(rt(C)===!1){let M=C.textures,z=C.width,X=C.height,Z=i.COLOR_BUFFER_BIT,he=C.stencilBuffer?i.DEPTH_STENCIL_ATTACHMENT:i.DEPTH_ATTACHMENT,me=n.get(C),j=M.length>1;if(j)for(let ve=0;ve<M.length;ve++)t.bindFramebuffer(i.FRAMEBUFFER,me.__webglMultisampledFramebuffer),i.framebufferRenderbuffer(i.FRAMEBUFFER,i.COLOR_ATTACHMENT0+ve,i.RENDERBUFFER,null),t.bindFramebuffer(i.FRAMEBUFFER,me.__webglFramebuffer),i.framebufferTexture2D(i.DRAW_FRAMEBUFFER,i.COLOR_ATTACHMENT0+ve,i.TEXTURE_2D,null,0);t.bindFramebuffer(i.READ_FRAMEBUFFER,me.__webglMultisampledFramebuffer);let ne=C.texture.mipmaps;ne&&ne.length>0?t.bindFramebuffer(i.DRAW_FRAMEBUFFER,me.__webglFramebuffer[0]):t.bindFramebuffer(i.DRAW_FRAMEBUFFER,me.__webglFramebuffer);for(let ve=0;ve<M.length;ve++){if(C.resolveDepthBuffer&&(C.depthBuffer&&(Z|=i.DEPTH_BUFFER_BIT),C.stencilBuffer&&C.resolveStencilBuffer&&(Z|=i.STENCIL_BUFFER_BIT)),j){i.framebufferRenderbuffer(i.READ_FRAMEBUFFER,i.COLOR_ATTACHMENT0,i.RENDERBUFFER,me.__webglColorRenderbuffer[ve]);let ke=n.get(M[ve]).__webglTexture;i.framebufferTexture2D(i.DRAW_FRAMEBUFFER,i.COLOR_ATTACHMENT0,i.TEXTURE_2D,ke,0)}i.blitFramebuffer(0,0,z,X,0,0,z,X,Z,i.NEAREST),l===!0&&(xe.length=0,Ye.length=0,xe.push(i.COLOR_ATTACHMENT0+ve),C.depthBuffer&&C.resolveDepthBuffer===!1&&(xe.push(he),Ye.push(he),i.invalidateFramebuffer(i.DRAW_FRAMEBUFFER,Ye)),i.invalidateFramebuffer(i.READ_FRAMEBUFFER,xe))}if(t.bindFramebuffer(i.READ_FRAMEBUFFER,null),t.bindFramebuffer(i.DRAW_FRAMEBUFFER,null),j)for(let ve=0;ve<M.length;ve++){t.bindFramebuffer(i.FRAMEBUFFER,me.__webglMultisampledFramebuffer),i.framebufferRenderbuffer(i.FRAMEBUFFER,i.COLOR_ATTACHMENT0+ve,i.RENDERBUFFER,me.__webglColorRenderbuffer[ve]);let ke=n.get(M[ve]).__webglTexture;t.bindFramebuffer(i.FRAMEBUFFER,me.__webglFramebuffer),i.framebufferTexture2D(i.DRAW_FRAMEBUFFER,i.COLOR_ATTACHMENT0+ve,i.TEXTURE_2D,ke,0)}t.bindFramebuffer(i.DRAW_FRAMEBUFFER,me.__webglMultisampledFramebuffer)}else if(C.depthBuffer&&C.resolveDepthBuffer===!1&&l){let M=C.stencilBuffer?i.DEPTH_STENCIL_ATTACHMENT:i.DEPTH_ATTACHMENT;i.invalidateFramebuffer(i.DRAW_FRAMEBUFFER,[M])}}}function Qe(C){return Math.min(r.maxSamples,C.samples)}function rt(C){let M=n.get(C);return C.samples>0&&e.has("WEBGL_multisampled_render_to_texture")===!0&&M.__useRenderToTexture!==!1}function I(C){let M=o.render.frame;h.get(C)!==M&&(h.set(C,M),C.update())}function It(C,M){let z=C.colorSpace,X=C.format,Z=C.type;return C.isCompressedTexture===!0||C.isVideoTexture===!0||z!==ea&&z!==In&&(Mt.getTransfer(z)===Lt?(X!==Ci||Z!==Ln)&&Xe("WebGLTextures: sRGB encoded textures have to use RGBAFormat and UnsignedByteType."):et("WebGLTextures: Unsupported texture color space:",z)),M}function xt(C){return typeof HTMLImageElement<"u"&&C instanceof HTMLImageElement?(c.width=C.naturalWidth||C.width,c.height=C.naturalHeight||C.height):typeof VideoFrame<"u"&&C instanceof VideoFrame?(c.width=C.displayWidth,c.height=C.displayHeight):(c.width=C.width,c.height=C.height),c}this.allocateTextureUnit=G,this.resetTextureUnits=D,this.getTextureUnits=U,this.setTextureUnits=F,this.setTexture2D=ee,this.setTexture2DArray=K,this.setTexture3D=pe,this.setTextureCube=ue,this.rebindTextures=se,this.setupRenderTarget=oe,this.updateRenderTargetMipmap=fe,this.updateMultisampleRenderTarget=He,this.setupDepthRenderbuffer=Q,this.setupFrameBufferTexture=Oe,this.useMultisampledRTT=rt,this.isReversedDepthBuffer=function(){return t.buffers.depth.getReversed()}}function rT(i,e){function t(n,r=In){let s,o=Mt.getTransfer(r);if(n===Ln)return i.UNSIGNED_BYTE;if(n===Ic)return i.UNSIGNED_SHORT_4_4_4_4;if(n===Dc)return i.UNSIGNED_SHORT_5_5_5_1;if(n===Cd)return i.UNSIGNED_INT_5_9_9_9_REV;if(n===Pd)return i.UNSIGNED_INT_10F_11F_11F_REV;if(n===Ad)return i.BYTE;if(n===Rd)return i.SHORT;if(n===uo)return i.UNSIGNED_SHORT;if(n===Lc)return i.INT;if(n===vi)return i.UNSIGNED_INT;if(n===Ri)return i.FLOAT;if(n===Kt)return i.HALF_FLOAT;if(n===Ld)return i.ALPHA;if(n===Id)return i.RGB;if(n===Ci)return i.RGBA;if(n===Qi)return i.DEPTH_COMPONENT;if(n===Yr)return i.DEPTH_STENCIL;if(n===po)return i.RED;if(n===Bc)return i.RED_INTEGER;if(n===Kr)return i.RG;if(n===Fc)return i.RG_INTEGER;if(n===Nc)return i.RGBA_INTEGER;if(n===Ca||n===Pa||n===La||n===Ia)if(o===Lt)if(s=e.get("WEBGL_compressed_texture_s3tc_srgb"),s!==null){if(n===Ca)return s.COMPRESSED_SRGB_S3TC_DXT1_EXT;if(n===Pa)return s.COMPRESSED_SRGB_ALPHA_S3TC_DXT1_EXT;if(n===La)return s.COMPRESSED_SRGB_ALPHA_S3TC_DXT3_EXT;if(n===Ia)return s.COMPRESSED_SRGB_ALPHA_S3TC_DXT5_EXT}else return null;else if(s=e.get("WEBGL_compressed_texture_s3tc"),s!==null){if(n===Ca)return s.COMPRESSED_RGB_S3TC_DXT1_EXT;if(n===Pa)return s.COMPRESSED_RGBA_S3TC_DXT1_EXT;if(n===La)return s.COMPRESSED_RGBA_S3TC_DXT3_EXT;if(n===Ia)return s.COMPRESSED_RGBA_S3TC_DXT5_EXT}else return null;if(n===Oc||n===Uc||n===Hc||n===zc)if(s=e.get("WEBGL_compressed_texture_pvrtc"),s!==null){if(n===Oc)return s.COMPRESSED_RGB_PVRTC_4BPPV1_IMG;if(n===Uc)return s.COMPRESSED_RGB_PVRTC_2BPPV1_IMG;if(n===Hc)return s.COMPRESSED_RGBA_PVRTC_4BPPV1_IMG;if(n===zc)return s.COMPRESSED_RGBA_PVRTC_2BPPV1_IMG}else return null;if(n===kc||n===Gc||n===Vc||n===Wc||n===Xc||n===Da||n===Yc)if(s=e.get("WEBGL_compressed_texture_etc"),s!==null){if(n===kc||n===Gc)return o===Lt?s.COMPRESSED_SRGB8_ETC2:s.COMPRESSED_RGB8_ETC2;if(n===Vc)return o===Lt?s.COMPRESSED_SRGB8_ALPHA8_ETC2_EAC:s.COMPRESSED_RGBA8_ETC2_EAC;if(n===Wc)return s.COMPRESSED_R11_EAC;if(n===Xc)return s.COMPRESSED_SIGNED_R11_EAC;if(n===Da)return s.COMPRESSED_RG11_EAC;if(n===Yc)return s.COMPRESSED_SIGNED_RG11_EAC}else return null;if(n===Kc||n===qc||n===Zc||n===jc||n===Jc||n===Qc||n===$c||n===eh||n===th||n===nh||n===ih||n===rh||n===sh||n===oh)if(s=e.get("WEBGL_compressed_texture_astc"),s!==null){if(n===Kc)return o===Lt?s.COMPRESSED_SRGB8_ALPHA8_ASTC_4x4_KHR:s.COMPRESSED_RGBA_ASTC_4x4_KHR;if(n===qc)return o===Lt?s.COMPRESSED_SRGB8_ALPHA8_ASTC_5x4_KHR:s.COMPRESSED_RGBA_ASTC_5x4_KHR;if(n===Zc)return o===Lt?s.COMPRESSED_SRGB8_ALPHA8_ASTC_5x5_KHR:s.COMPRESSED_RGBA_ASTC_5x5_KHR;if(n===jc)return o===Lt?s.COMPRESSED_SRGB8_ALPHA8_ASTC_6x5_KHR:s.COMPRESSED_RGBA_ASTC_6x5_KHR;if(n===Jc)return o===Lt?s.COMPRESSED_SRGB8_ALPHA8_ASTC_6x6_KHR:s.COMPRESSED_RGBA_ASTC_6x6_KHR;if(n===Qc)return o===Lt?s.COMPRESSED_SRGB8_ALPHA8_ASTC_8x5_KHR:s.COMPRESSED_RGBA_ASTC_8x5_KHR;if(n===$c)return o===Lt?s.COMPRESSED_SRGB8_ALPHA8_ASTC_8x6_KHR:s.COMPRESSED_RGBA_ASTC_8x6_KHR;if(n===eh)return o===Lt?s.COMPRESSED_SRGB8_ALPHA8_ASTC_8x8_KHR:s.COMPRESSED_RGBA_ASTC_8x8_KHR;if(n===th)return o===Lt?s.COMPRESSED_SRGB8_ALPHA8_ASTC_10x5_KHR:s.COMPRESSED_RGBA_ASTC_10x5_KHR;if(n===nh)return o===Lt?s.COMPRESSED_SRGB8_ALPHA8_ASTC_10x6_KHR:s.COMPRESSED_RGBA_ASTC_10x6_KHR;if(n===ih)return o===Lt?s.COMPRESSED_SRGB8_ALPHA8_ASTC_10x8_KHR:s.COMPRESSED_RGBA_ASTC_10x8_KHR;if(n===rh)return o===Lt?s.COMPRESSED_SRGB8_ALPHA8_ASTC_10x10_KHR:s.COMPRESSED_RGBA_ASTC_10x10_KHR;if(n===sh)return o===Lt?s.COMPRESSED_SRGB8_ALPHA8_ASTC_12x10_KHR:s.COMPRESSED_RGBA_ASTC_12x10_KHR;if(n===oh)return o===Lt?s.COMPRESSED_SRGB8_ALPHA8_ASTC_12x12_KHR:s.COMPRESSED_RGBA_ASTC_12x12_KHR}else return null;if(n===ah||n===lh||n===ch)if(s=e.get("EXT_texture_compression_bptc"),s!==null){if(n===ah)return o===Lt?s.COMPRESSED_SRGB_ALPHA_BPTC_UNORM_EXT:s.COMPRESSED_RGBA_BPTC_UNORM_EXT;if(n===lh)return s.COMPRESSED_RGB_BPTC_SIGNED_FLOAT_EXT;if(n===ch)return s.COMPRESSED_RGB_BPTC_UNSIGNED_FLOAT_EXT}else return null;if(n===hh||n===uh||n===Ba||n===dh)if(s=e.get("EXT_texture_compression_rgtc"),s!==null){if(n===hh)return s.COMPRESSED_RED_RGTC1_EXT;if(n===uh)return s.COMPRESSED_SIGNED_RED_RGTC1_EXT;if(n===Ba)return s.COMPRESSED_RED_GREEN_RGTC2_EXT;if(n===dh)return s.COMPRESSED_SIGNED_RED_GREEN_RGTC2_EXT}else return null;return n===fo?i.UNSIGNED_INT_24_8:i[n]!==void 0?i[n]:null}return{convert:t}}var sT=`
void main() {

	gl_Position = vec4( position, 1.0 );

}`,oT=`
uniform sampler2DArray depthColor;
uniform float depthWidth;
uniform float depthHeight;

void main() {

	vec2 coord = vec2( gl_FragCoord.x / depthWidth, gl_FragCoord.y / depthHeight );

	if ( coord.x >= 1.0 ) {

		gl_FragDepth = texture( depthColor, vec3( coord.x - 1.0, coord.y, 1 ) ).r;

	} else {

		gl_FragDepth = texture( depthColor, vec3( coord.x, coord.y, 0 ) ).r;

	}

}`,tf=class{constructor(){this.texture=null,this.mesh=null,this.depthNear=0,this.depthFar=0}init(e,t){if(this.texture===null){let n=new la(e.texture);(e.depthNear!==t.depthNear||e.depthFar!==t.depthFar)&&(this.depthNear=e.depthNear,this.depthFar=e.depthFar),this.texture=n}}getMesh(e){if(this.texture!==null&&this.mesh===null){let t=e.cameras[0].viewport,n=new at({vertexShader:sT,fragmentShader:oT,uniforms:{depthColor:{value:this.texture},depthWidth:{value:t.z},depthHeight:{value:t.w}}});this.mesh=new Ae(new Fe(20,20),n)}return this.mesh}reset(){this.texture=null,this.mesh=null}getDepthTexture(){return this.texture}},nf=class extends Ui{constructor(e,t){super();let n=this,r=null,s=1,o=null,a="local-floor",l=1,c=null,h=null,d=null,u=null,f=null,p=null,x=typeof XRWebGLBinding<"u",g=new tf,m={},y=t.getContextAttributes(),S=null,v=null,A=[],T=[],R=new Y,b=null,w=new Hn;w.viewport=new qe;let P=new Hn;P.viewport=new qe;let L=[w,P],O=new Ac,D=null,U=null;this.cameraAutoUpdate=!0,this.enabled=!1,this.isPresenting=!1,this.getController=function(J){let $=A[J];return $===void 0&&($=new so,A[J]=$),$.getTargetRaySpace()},this.getControllerGrip=function(J){let $=A[J];return $===void 0&&($=new so,A[J]=$),$.getGripSpace()},this.getHand=function(J){let $=A[J];return $===void 0&&($=new so,A[J]=$),$.getHandSpace()};function F(J){let $=T.indexOf(J.inputSource);if($===-1)return;let ie=A[$];ie!==void 0&&(ie.update(J.inputSource,J.frame,c||o),ie.dispatchEvent({type:J.type,data:J.inputSource}))}function G(){r.removeEventListener("select",F),r.removeEventListener("selectstart",F),r.removeEventListener("selectend",F),r.removeEventListener("squeeze",F),r.removeEventListener("squeezestart",F),r.removeEventListener("squeezeend",F),r.removeEventListener("end",G),r.removeEventListener("inputsourceschange",k);for(let J=0;J<A.length;J++){let $=T[J];$!==null&&(T[J]=null,A[J].disconnect($))}D=null,U=null,g.reset();for(let J in m)delete m[J];e.setRenderTarget(S),f=null,u=null,d=null,r=null,v=null,Ze.stop(),n.isPresenting=!1,e.setPixelRatio(b),e.setSize(R.width,R.height,!1),n.dispatchEvent({type:"sessionend"})}this.setFramebufferScaleFactor=function(J){s=J,n.isPresenting===!0&&Xe("WebXRManager: Cannot change framebuffer scale while presenting.")},this.setReferenceSpaceType=function(J){a=J,n.isPresenting===!0&&Xe("WebXRManager: Cannot change reference space type while presenting.")},this.getReferenceSpace=function(){return c||o},this.setReferenceSpace=function(J){c=J},this.getBaseLayer=function(){return u!==null?u:f},this.getBinding=function(){return d===null&&x&&(d=new XRWebGLBinding(r,t)),d},this.getFrame=function(){return p},this.getSession=function(){return r},this.setSession=async function(J){if(r=J,r!==null){if(S=e.getRenderTarget(),r.addEventListener("select",F),r.addEventListener("selectstart",F),r.addEventListener("selectend",F),r.addEventListener("squeeze",F),r.addEventListener("squeezestart",F),r.addEventListener("squeezeend",F),r.addEventListener("end",G),r.addEventListener("inputsourceschange",k),y.xrCompatible!==!0&&await t.makeXRCompatible(),b=e.getPixelRatio(),e.getSize(R),x&&"createProjectionLayer"in XRWebGLBinding.prototype){let ie=null,Be=null,je=null;y.depth&&(je=y.stencil?t.DEPTH24_STENCIL8:t.DEPTH_COMPONENT24,ie=y.stencil?Yr:Qi,Be=y.stencil?fo:vi);let Oe={colorFormat:t.RGBA8,depthFormat:je,scaleFactor:s};d=this.getBinding(),u=d.createProjectionLayer(Oe),r.updateRenderState({layers:[u]}),e.setPixelRatio(1),e.setSize(u.textureWidth,u.textureHeight,!1),v=new Nt(u.textureWidth,u.textureHeight,{format:Ci,type:Ln,depthTexture:new ki(u.textureWidth,u.textureHeight,Be,void 0,void 0,void 0,void 0,void 0,void 0,ie),stencilBuffer:y.stencil,colorSpace:e.outputColorSpace,samples:y.antialias?4:0,resolveDepthBuffer:u.ignoreDepthValues===!1,resolveStencilBuffer:u.ignoreDepthValues===!1})}else{let ie={antialias:y.antialias,alpha:!0,depth:y.depth,stencil:y.stencil,framebufferScaleFactor:s};f=new XRWebGLLayer(r,t,ie),r.updateRenderState({baseLayer:f}),e.setPixelRatio(1),e.setSize(f.framebufferWidth,f.framebufferHeight,!1),v=new Nt(f.framebufferWidth,f.framebufferHeight,{format:Ci,type:Ln,colorSpace:e.outputColorSpace,stencilBuffer:y.stencil,resolveDepthBuffer:f.ignoreDepthValues===!1,resolveStencilBuffer:f.ignoreDepthValues===!1})}v.isXRRenderTarget=!0,this.setFoveation(l),c=null,o=await r.requestReferenceSpace(a),Ze.setContext(r),Ze.start(),n.isPresenting=!0,n.dispatchEvent({type:"sessionstart"})}},this.getEnvironmentBlendMode=function(){if(r!==null)return r.environmentBlendMode},this.getDepthTexture=function(){return g.getDepthTexture()};function k(J){for(let $=0;$<J.removed.length;$++){let ie=J.removed[$],Be=T.indexOf(ie);Be>=0&&(T[Be]=null,A[Be].disconnect(ie))}for(let $=0;$<J.added.length;$++){let ie=J.added[$],Be=T.indexOf(ie);if(Be===-1){for(let Oe=0;Oe<A.length;Oe++)if(Oe>=T.length){T.push(ie),Be=Oe;break}else if(T[Oe]===null){T[Oe]=ie,Be=Oe;break}if(Be===-1)break}let je=A[Be];je&&je.connect(ie)}}let ee=new _,K=new _;function pe(J,$,ie){ee.setFromMatrixPosition($.matrixWorld),K.setFromMatrixPosition(ie.matrixWorld);let Be=ee.distanceTo(K),je=$.projectionMatrix.elements,Oe=ie.projectionMatrix.elements,St=je[14]/(je[10]-1),Re=je[14]/(je[10]+1),Q=(je[9]+1)/je[5],se=(je[9]-1)/je[5],oe=(je[8]-1)/je[0],fe=(Oe[8]+1)/Oe[0],xe=St*oe,Ye=St*fe,He=Be/(-oe+fe),Qe=He*-oe;if($.matrixWorld.decompose(J.position,J.quaternion,J.scale),J.translateX(Qe),J.translateZ(He),J.matrixWorld.compose(J.position,J.quaternion,J.scale),J.matrixWorldInverse.copy(J.matrixWorld).invert(),je[10]===-1)J.projectionMatrix.copy($.projectionMatrix),J.projectionMatrixInverse.copy($.projectionMatrixInverse);else{let rt=St+He,I=Re+He,It=xe-Qe,xt=Ye+(Be-Qe),C=Q*Re/I*rt,M=se*Re/I*rt;J.projectionMatrix.makePerspective(It,xt,C,M,rt,I),J.projectionMatrixInverse.copy(J.projectionMatrix).invert()}}function ue(J,$){$===null?J.matrixWorld.copy(J.matrix):J.matrixWorld.multiplyMatrices($.matrixWorld,J.matrix),J.matrixWorldInverse.copy(J.matrixWorld).invert()}this.updateCamera=function(J){if(r===null)return;let $=J.near,ie=J.far;g.texture!==null&&(g.depthNear>0&&($=g.depthNear),g.depthFar>0&&(ie=g.depthFar)),O.near=P.near=w.near=$,O.far=P.far=w.far=ie,(D!==O.near||U!==O.far)&&(r.updateRenderState({depthNear:O.near,depthFar:O.far}),D=O.near,U=O.far),O.layers.mask=J.layers.mask|6,w.layers.mask=O.layers.mask&-5,P.layers.mask=O.layers.mask&-3;let Be=J.parent,je=O.cameras;ue(O,Be);for(let Oe=0;Oe<je.length;Oe++)ue(je[Oe],Be);je.length===2?pe(O,w,P):O.projectionMatrix.copy(w.projectionMatrix),Te(J,O,Be)};function Te(J,$,ie){ie===null?J.matrix.copy($.matrixWorld):(J.matrix.copy(ie.matrixWorld),J.matrix.invert(),J.matrix.multiply($.matrixWorld)),J.matrix.decompose(J.position,J.quaternion,J.scale),J.updateMatrixWorld(!0),J.projectionMatrix.copy($.projectionMatrix),J.projectionMatrixInverse.copy($.projectionMatrixInverse),J.isPerspectiveCamera&&(J.fov=fs*2*Math.atan(1/J.projectionMatrix.elements[5]),J.zoom=1)}this.getCamera=function(){return O},this.getFoveation=function(){if(!(u===null&&f===null))return l},this.setFoveation=function(J){l=J,u!==null&&(u.fixedFoveation=J),f!==null&&f.fixedFoveation!==void 0&&(f.fixedFoveation=J)},this.hasDepthSensing=function(){return g.texture!==null},this.getDepthSensingMesh=function(){return g.getMesh(O)},this.getCameraTexture=function(J){return m[J]};let ht=null;function Ft(J,$){if(h=$.getViewerPose(c||o),p=$,h!==null){let ie=h.views;f!==null&&(e.setRenderTargetFramebuffer(v,f.framebuffer),e.setRenderTarget(v));let Be=!1;ie.length!==O.cameras.length&&(O.cameras.length=0,Be=!0);for(let Re=0;Re<ie.length;Re++){let Q=ie[Re],se=null;if(f!==null)se=f.getViewport(Q);else{let fe=d.getViewSubImage(u,Q);se=fe.viewport,Re===0&&(e.setRenderTargetTextures(v,fe.colorTexture,fe.depthStencilTexture),e.setRenderTarget(v))}let oe=L[Re];oe===void 0&&(oe=new Hn,oe.layers.enable(Re),oe.viewport=new qe,L[Re]=oe),oe.matrix.fromArray(Q.transform.matrix),oe.matrix.decompose(oe.position,oe.quaternion,oe.scale),oe.projectionMatrix.fromArray(Q.projectionMatrix),oe.projectionMatrixInverse.copy(oe.projectionMatrix).invert(),oe.viewport.set(se.x,se.y,se.width,se.height),Re===0&&(O.matrix.copy(oe.matrix),O.matrix.decompose(O.position,O.quaternion,O.scale)),Be===!0&&O.cameras.push(oe)}let je=r.enabledFeatures;if(je&&je.includes("depth-sensing")&&r.depthUsage=="gpu-optimized"&&x){d=n.getBinding();let Re=d.getDepthInformation(ie[0]);Re&&Re.isValid&&Re.texture&&g.init(Re,r.renderState)}if(je&&je.includes("camera-access")&&x){e.state.unbindTexture(),d=n.getBinding();for(let Re=0;Re<ie.length;Re++){let Q=ie[Re].camera;if(Q){let se=m[Q];se||(se=new la,m[Q]=se);let oe=d.getCameraImage(Q);se.sourceTexture=oe}}}}for(let ie=0;ie<A.length;ie++){let Be=T[ie],je=A[ie];Be!==null&&je!==void 0&&je.update(Be,$,c||o)}ht&&ht(J,$),$.detectedPlanes&&n.dispatchEvent({type:"planesdetected",data:$}),p=null}let Ze=new r0;Ze.setAnimationLoop(Ft),this.setAnimationLoop=function(J){ht=J},this.dispose=function(){}}},aT=new Ve,h0=new ot;h0.set(-1,0,0,0,1,0,0,0,1);function lT(i,e){function t(g,m){g.matrixAutoUpdate===!0&&g.updateMatrix(),m.value.copy(g.matrix)}function n(g,m){m.color.getRGB(g.fogColor.value,Ud(i)),m.isFog?(g.fogNear.value=m.near,g.fogFar.value=m.far):m.isFogExp2&&(g.fogDensity.value=m.density)}function r(g,m,y,S,v){m.isNodeMaterial?m.uniformsNeedUpdate=!1:m.isMeshBasicMaterial?s(g,m):m.isMeshLambertMaterial?(s(g,m),m.envMap&&(g.envMapIntensity.value=m.envMapIntensity)):m.isMeshToonMaterial?(s(g,m),d(g,m)):m.isMeshPhongMaterial?(s(g,m),h(g,m),m.envMap&&(g.envMapIntensity.value=m.envMapIntensity)):m.isMeshStandardMaterial?(s(g,m),u(g,m),m.isMeshPhysicalMaterial&&f(g,m,v)):m.isMeshMatcapMaterial?(s(g,m),p(g,m)):m.isMeshDepthMaterial?s(g,m):m.isMeshDistanceMaterial?(s(g,m),x(g,m)):m.isMeshNormalMaterial?s(g,m):m.isLineBasicMaterial?(o(g,m),m.isLineDashedMaterial&&a(g,m)):m.isPointsMaterial?l(g,m,y,S):m.isSpriteMaterial?c(g,m):m.isShadowMaterial?(g.color.value.copy(m.color),g.opacity.value=m.opacity):m.isShaderMaterial&&(m.uniformsNeedUpdate=!1)}function s(g,m){g.opacity.value=m.opacity,m.color&&g.diffuse.value.copy(m.color),m.emissive&&g.emissive.value.copy(m.emissive).multiplyScalar(m.emissiveIntensity),m.map&&(g.map.value=m.map,t(m.map,g.mapTransform)),m.alphaMap&&(g.alphaMap.value=m.alphaMap,t(m.alphaMap,g.alphaMapTransform)),m.bumpMap&&(g.bumpMap.value=m.bumpMap,t(m.bumpMap,g.bumpMapTransform),g.bumpScale.value=m.bumpScale,m.side===jn&&(g.bumpScale.value*=-1)),m.normalMap&&(g.normalMap.value=m.normalMap,t(m.normalMap,g.normalMapTransform),g.normalScale.value.copy(m.normalScale),m.side===jn&&g.normalScale.value.negate()),m.displacementMap&&(g.displacementMap.value=m.displacementMap,t(m.displacementMap,g.displacementMapTransform),g.displacementScale.value=m.displacementScale,g.displacementBias.value=m.displacementBias),m.emissiveMap&&(g.emissiveMap.value=m.emissiveMap,t(m.emissiveMap,g.emissiveMapTransform)),m.specularMap&&(g.specularMap.value=m.specularMap,t(m.specularMap,g.specularMapTransform)),m.alphaTest>0&&(g.alphaTest.value=m.alphaTest);let y=e.get(m),S=y.envMap,v=y.envMapRotation;S&&(g.envMap.value=S,g.envMapRotation.value.setFromMatrix4(aT.makeRotationFromEuler(v)).transpose(),S.isCubeTexture&&S.isRenderTargetTexture===!1&&g.envMapRotation.value.premultiply(h0),g.reflectivity.value=m.reflectivity,g.ior.value=m.ior,g.refractionRatio.value=m.refractionRatio),m.lightMap&&(g.lightMap.value=m.lightMap,g.lightMapIntensity.value=m.lightMapIntensity,t(m.lightMap,g.lightMapTransform)),m.aoMap&&(g.aoMap.value=m.aoMap,g.aoMapIntensity.value=m.aoMapIntensity,t(m.aoMap,g.aoMapTransform))}function o(g,m){g.diffuse.value.copy(m.color),g.opacity.value=m.opacity,m.map&&(g.map.value=m.map,t(m.map,g.mapTransform))}function a(g,m){g.dashSize.value=m.dashSize,g.totalSize.value=m.dashSize+m.gapSize,g.scale.value=m.scale}function l(g,m,y,S){g.diffuse.value.copy(m.color),g.opacity.value=m.opacity,g.size.value=m.size*y,g.scale.value=S*.5,m.map&&(g.map.value=m.map,t(m.map,g.uvTransform)),m.alphaMap&&(g.alphaMap.value=m.alphaMap,t(m.alphaMap,g.alphaMapTransform)),m.alphaTest>0&&(g.alphaTest.value=m.alphaTest)}function c(g,m){g.diffuse.value.copy(m.color),g.opacity.value=m.opacity,g.rotation.value=m.rotation,m.map&&(g.map.value=m.map,t(m.map,g.mapTransform)),m.alphaMap&&(g.alphaMap.value=m.alphaMap,t(m.alphaMap,g.alphaMapTransform)),m.alphaTest>0&&(g.alphaTest.value=m.alphaTest)}function h(g,m){g.specular.value.copy(m.specular),g.shininess.value=Math.max(m.shininess,1e-4)}function d(g,m){m.gradientMap&&(g.gradientMap.value=m.gradientMap)}function u(g,m){g.metalness.value=m.metalness,m.metalnessMap&&(g.metalnessMap.value=m.metalnessMap,t(m.metalnessMap,g.metalnessMapTransform)),g.roughness.value=m.roughness,m.roughnessMap&&(g.roughnessMap.value=m.roughnessMap,t(m.roughnessMap,g.roughnessMapTransform)),m.envMap&&(g.envMapIntensity.value=m.envMapIntensity)}function f(g,m,y){g.ior.value=m.ior,m.sheen>0&&(g.sheenColor.value.copy(m.sheenColor).multiplyScalar(m.sheen),g.sheenRoughness.value=m.sheenRoughness,m.sheenColorMap&&(g.sheenColorMap.value=m.sheenColorMap,t(m.sheenColorMap,g.sheenColorMapTransform)),m.sheenRoughnessMap&&(g.sheenRoughnessMap.value=m.sheenRoughnessMap,t(m.sheenRoughnessMap,g.sheenRoughnessMapTransform))),m.clearcoat>0&&(g.clearcoat.value=m.clearcoat,g.clearcoatRoughness.value=m.clearcoatRoughness,m.clearcoatMap&&(g.clearcoatMap.value=m.clearcoatMap,t(m.clearcoatMap,g.clearcoatMapTransform)),m.clearcoatRoughnessMap&&(g.clearcoatRoughnessMap.value=m.clearcoatRoughnessMap,t(m.clearcoatRoughnessMap,g.clearcoatRoughnessMapTransform)),m.clearcoatNormalMap&&(g.clearcoatNormalMap.value=m.clearcoatNormalMap,t(m.clearcoatNormalMap,g.clearcoatNormalMapTransform),g.clearcoatNormalScale.value.copy(m.clearcoatNormalScale),m.side===jn&&g.clearcoatNormalScale.value.negate())),m.dispersion>0&&(g.dispersion.value=m.dispersion),m.iridescence>0&&(g.iridescence.value=m.iridescence,g.iridescenceIOR.value=m.iridescenceIOR,g.iridescenceThicknessMinimum.value=m.iridescenceThicknessRange[0],g.iridescenceThicknessMaximum.value=m.iridescenceThicknessRange[1],m.iridescenceMap&&(g.iridescenceMap.value=m.iridescenceMap,t(m.iridescenceMap,g.iridescenceMapTransform)),m.iridescenceThicknessMap&&(g.iridescenceThicknessMap.value=m.iridescenceThicknessMap,t(m.iridescenceThicknessMap,g.iridescenceThicknessMapTransform))),m.transmission>0&&(g.transmission.value=m.transmission,g.transmissionSamplerMap.value=y.texture,g.transmissionSamplerSize.value.set(y.width,y.height),m.transmissionMap&&(g.transmissionMap.value=m.transmissionMap,t(m.transmissionMap,g.transmissionMapTransform)),g.thickness.value=m.thickness,m.thicknessMap&&(g.thicknessMap.value=m.thicknessMap,t(m.thicknessMap,g.thicknessMapTransform)),g.attenuationDistance.value=m.attenuationDistance,g.attenuationColor.value.copy(m.attenuationColor)),m.anisotropy>0&&(g.anisotropyVector.value.set(m.anisotropy*Math.cos(m.anisotropyRotation),m.anisotropy*Math.sin(m.anisotropyRotation)),m.anisotropyMap&&(g.anisotropyMap.value=m.anisotropyMap,t(m.anisotropyMap,g.anisotropyMapTransform))),g.specularIntensity.value=m.specularIntensity,g.specularColor.value.copy(m.specularColor),m.specularColorMap&&(g.specularColorMap.value=m.specularColorMap,t(m.specularColorMap,g.specularColorMapTransform)),m.specularIntensityMap&&(g.specularIntensityMap.value=m.specularIntensityMap,t(m.specularIntensityMap,g.specularIntensityMapTransform))}function p(g,m){m.matcap&&(g.matcap.value=m.matcap)}function x(g,m){let y=e.get(m).light;g.referencePosition.value.setFromMatrixPosition(y.matrixWorld),g.nearDistance.value=y.shadow.camera.near,g.farDistance.value=y.shadow.camera.far}return{refreshFogUniforms:n,refreshMaterialUniforms:r}}function cT(i,e,t,n){let r={},s={},o=[],a=i.getParameter(i.MAX_UNIFORM_BUFFER_BINDINGS);function l(v,A){let T=A.program;n.uniformBlockBinding(v,T)}function c(v,A){let T=r[v.id];T===void 0&&(g(v),T=h(v),r[v.id]=T,v.addEventListener("dispose",y));let R=A.program;n.updateUBOMapping(v,R);let b=e.render.frame;s[v.id]!==b&&(u(v),s[v.id]=b)}function h(v){let A=d();v.__bindingPointIndex=A;let T=i.createBuffer(),R=v.__size,b=v.usage;return i.bindBuffer(i.UNIFORM_BUFFER,T),i.bufferData(i.UNIFORM_BUFFER,R,b),i.bindBuffer(i.UNIFORM_BUFFER,null),i.bindBufferBase(i.UNIFORM_BUFFER,A,T),T}function d(){for(let v=0;v<a;v++)if(o.indexOf(v)===-1)return o.push(v),v;return et("WebGLRenderer: Maximum number of simultaneously usable uniforms groups reached."),0}function u(v){let A=r[v.id],T=v.uniforms,R=v.__cache;i.bindBuffer(i.UNIFORM_BUFFER,A);for(let b=0,w=T.length;b<w;b++){let P=T[b];if(Array.isArray(P))for(let L=0,O=P.length;L<O;L++)f(P[L],b,L,R);else f(P,b,0,R)}i.bindBuffer(i.UNIFORM_BUFFER,null)}function f(v,A,T,R){if(x(v,A,T,R)===!0){let b=v.__offset,w=v.value;if(Array.isArray(w)){let P=0;for(let L=0;L<w.length;L++){let O=w[L],D=m(O);p(O,v.__data,P),typeof O!="number"&&typeof O!="boolean"&&!O.isMatrix3&&!ArrayBuffer.isView(O)&&(P+=D.storage/Float32Array.BYTES_PER_ELEMENT)}}else p(w,v.__data,0);i.bufferSubData(i.UNIFORM_BUFFER,b,v.__data)}}function p(v,A,T){typeof v=="number"||typeof v=="boolean"?A[0]=v:v.isMatrix3?(A[0]=v.elements[0],A[1]=v.elements[1],A[2]=v.elements[2],A[3]=0,A[4]=v.elements[3],A[5]=v.elements[4],A[6]=v.elements[5],A[7]=0,A[8]=v.elements[6],A[9]=v.elements[7],A[10]=v.elements[8],A[11]=0):ArrayBuffer.isView(v)?A.set(new v.constructor(v.buffer,v.byteOffset,A.length)):v.toArray(A,T)}function x(v,A,T,R){let b=v.value,w=A+"_"+T;if(R[w]===void 0)return typeof b=="number"||typeof b=="boolean"?R[w]=b:ArrayBuffer.isView(b)?R[w]=b.slice():R[w]=b.clone(),!0;{let P=R[w];if(typeof b=="number"||typeof b=="boolean"){if(P!==b)return R[w]=b,!0}else{if(ArrayBuffer.isView(b))return!0;if(P.equals(b)===!1)return P.copy(b),!0}}return!1}function g(v){let A=v.uniforms,T=0,R=16;for(let w=0,P=A.length;w<P;w++){let L=Array.isArray(A[w])?A[w]:[A[w]];for(let O=0,D=L.length;O<D;O++){let U=L[O],F=Array.isArray(U.value)?U.value:[U.value];for(let G=0,k=F.length;G<k;G++){let ee=F[G],K=m(ee),pe=T%R,ue=pe%K.boundary,Te=pe+ue;T+=ue,Te!==0&&R-Te<K.storage&&(T+=R-Te),U.__data=new Float32Array(K.storage/Float32Array.BYTES_PER_ELEMENT),U.__offset=T,T+=K.storage}}}let b=T%R;return b>0&&(T+=R-b),v.__size=T,v.__cache={},this}function m(v){let A={boundary:0,storage:0};return typeof v=="number"||typeof v=="boolean"?(A.boundary=4,A.storage=4):v.isVector2?(A.boundary=8,A.storage=8):v.isVector3||v.isColor?(A.boundary=16,A.storage=12):v.isVector4?(A.boundary=16,A.storage=16):v.isMatrix3?(A.boundary=48,A.storage=48):v.isMatrix4?(A.boundary=64,A.storage=64):v.isTexture?Xe("WebGLRenderer: Texture samplers can not be part of an uniforms group."):ArrayBuffer.isView(v)?(A.boundary=16,A.storage=v.byteLength):Xe("WebGLRenderer: Unsupported uniform value type.",v),A}function y(v){let A=v.target;A.removeEventListener("dispose",y);let T=o.indexOf(A.__bindingPointIndex);o.splice(T,1),i.deleteBuffer(r[A.id]),delete r[A.id],delete s[A.id]}function S(){for(let v in r)i.deleteBuffer(r[v]);o=[],r={},s={}}return{bind:l,update:c,dispose:S}}var hT=new Uint16Array([12469,15057,12620,14925,13266,14620,13807,14376,14323,13990,14545,13625,14713,13328,14840,12882,14931,12528,14996,12233,15039,11829,15066,11525,15080,11295,15085,10976,15082,10705,15073,10495,13880,14564,13898,14542,13977,14430,14158,14124,14393,13732,14556,13410,14702,12996,14814,12596,14891,12291,14937,11834,14957,11489,14958,11194,14943,10803,14921,10506,14893,10278,14858,9960,14484,14039,14487,14025,14499,13941,14524,13740,14574,13468,14654,13106,14743,12678,14818,12344,14867,11893,14889,11509,14893,11180,14881,10751,14852,10428,14812,10128,14765,9754,14712,9466,14764,13480,14764,13475,14766,13440,14766,13347,14769,13070,14786,12713,14816,12387,14844,11957,14860,11549,14868,11215,14855,10751,14825,10403,14782,10044,14729,9651,14666,9352,14599,9029,14967,12835,14966,12831,14963,12804,14954,12723,14936,12564,14917,12347,14900,11958,14886,11569,14878,11247,14859,10765,14828,10401,14784,10011,14727,9600,14660,9289,14586,8893,14508,8533,15111,12234,15110,12234,15104,12216,15092,12156,15067,12010,15028,11776,14981,11500,14942,11205,14902,10752,14861,10393,14812,9991,14752,9570,14682,9252,14603,8808,14519,8445,14431,8145,15209,11449,15208,11451,15202,11451,15190,11438,15163,11384,15117,11274,15055,10979,14994,10648,14932,10343,14871,9936,14803,9532,14729,9218,14645,8742,14556,8381,14461,8020,14365,7603,15273,10603,15272,10607,15267,10619,15256,10631,15231,10614,15182,10535,15118,10389,15042,10167,14963,9787,14883,9447,14800,9115,14710,8665,14615,8318,14514,7911,14411,7507,14279,7198,15314,9675,15313,9683,15309,9712,15298,9759,15277,9797,15229,9773,15166,9668,15084,9487,14995,9274,14898,8910,14800,8539,14697,8234,14590,7790,14479,7409,14367,7067,14178,6621,15337,8619,15337,8631,15333,8677,15325,8769,15305,8871,15264,8940,15202,8909,15119,8775,15022,8565,14916,8328,14804,8009,14688,7614,14569,7287,14448,6888,14321,6483,14088,6171,15350,7402,15350,7419,15347,7480,15340,7613,15322,7804,15287,7973,15229,8057,15148,8012,15046,7846,14933,7611,14810,7357,14682,7069,14552,6656,14421,6316,14251,5948,14007,5528,15356,5942,15356,5977,15353,6119,15348,6294,15332,6551,15302,6824,15249,7044,15171,7122,15070,7050,14949,6861,14818,6611,14679,6349,14538,6067,14398,5651,14189,5311,13935,4958,15359,4123,15359,4153,15356,4296,15353,4646,15338,5160,15311,5508,15263,5829,15188,6042,15088,6094,14966,6001,14826,5796,14678,5543,14527,5287,14377,4985,14133,4586,13869,4257,15360,1563,15360,1642,15358,2076,15354,2636,15341,3350,15317,4019,15273,4429,15203,4732,15105,4911,14981,4932,14836,4818,14679,4621,14517,4386,14359,4156,14083,3795,13808,3437,15360,122,15360,137,15358,285,15355,636,15344,1274,15322,2177,15281,2765,15215,3223,15120,3451,14995,3569,14846,3567,14681,3466,14511,3305,14344,3121,14037,2800,13753,2467,15360,0,15360,1,15359,21,15355,89,15346,253,15325,479,15287,796,15225,1148,15133,1492,15008,1749,14856,1882,14685,1886,14506,1783,14324,1608,13996,1398,13702,1183]),tr=null;function uT(){return tr===null&&(tr=new pr(hT,16,16,Kr,Kt),tr.name="DFG_LUT",tr.minFilter=xn,tr.magFilter=xn,tr.wrapS=Ti,tr.wrapT=Ti,tr.generateMipmaps=!1,tr.needsUpdate=!0),tr}var bh=class{constructor(e={}){let{canvas:t=wm(),context:n=null,depth:r=!0,stencil:s=!1,alpha:o=!1,antialias:a=!1,premultipliedAlpha:l=!0,preserveDrawingBuffer:c=!1,powerPreference:h="default",failIfMajorPerformanceCaveat:d=!1,reversedDepthBuffer:u=!1,outputBufferType:f=Ln}=e;this.isWebGLRenderer=!0;let p;if(n!==null){if(typeof WebGLRenderingContext<"u"&&n instanceof WebGLRenderingContext)throw new Error("THREE.WebGLRenderer: WebGL 1 is not supported since r163.");p=n.getContextAttributes().alpha}else p=o;let x=f,g=new Set([Nc,Fc,Bc]),m=new Set([Ln,vi,uo,fo,Ic,Dc]),y=new Uint32Array(4),S=new Int32Array(4),v=new _,A=null,T=null,R=[],b=[],w=null;this.domElement=t,this.debug={checkShaderErrors:!0,onShaderError:null},this.autoClear=!0,this.autoClearColor=!0,this.autoClearDepth=!0,this.autoClearStencil=!0,this.sortObjects=!0,this.clippingPlanes=[],this.localClippingEnabled=!1,this.toneMapping=Gi,this.toneMappingExposure=1,this.transmissionResolutionScale=1;let P=this,L=!1,O=null,D=null,U=null,F=null;this._outputColorSpace=Gt;let G=0,k=0,ee=null,K=-1,pe=null,ue=new qe,Te=new qe,ht=null,Ft=new re(0),Ze=0,J=t.width,$=t.height,ie=1,Be=null,je=null,Oe=new qe(0,0,J,$),St=new qe(0,0,J,$),Re=!1,Q=new oo,se=!1,oe=!1,fe=new Ve,xe=new _,Ye=new qe,He={background:null,fog:null,environment:null,overrideMaterial:null,isScene:!0},Qe=!1;function rt(){return ee===null?ie:1}let I=n;function It(E,H){return t.getContext(E,H)}try{let E={alpha:!0,depth:r,stencil:s,antialias:a,premultipliedAlpha:l,preserveDrawingBuffer:c,powerPreference:h,failIfMajorPerformanceCaveat:d};if("setAttribute"in t&&t.setAttribute("data-engine",`three.js r${"185"}`),t.addEventListener("webglcontextlost",en,!1),t.addEventListener("webglcontextrestored",Wt,!1),t.addEventListener("webglcontextcreationerror",Ki,!1),I===null){let H="webgl2";if(I=It(H,E),I===null)throw It(H)?new Error("THREE.WebGLRenderer: Error creating WebGL context with your selected attributes."):new Error("THREE.WebGLRenderer: Error creating WebGL context.")}}catch(E){throw et("WebGLRenderer: "+E.message),E}let xt,C,M,z,X,Z,he,me,j,ne,ve,ke,Se,ye,Ke,$e,ut,N,ge,te,be,Ce,ae;function ze(){xt=new vE(I),xt.init(),be=new rT(I,xt),C=new hE(I,xt,e,be),M=new nT(I,xt),C.reversedDepthBuffer&&u&&M.buffers.depth.setReversed(!0),D=I.createFramebuffer(),U=I.createFramebuffer(),F=I.createFramebuffer(),z=new ME(I),X=new G_,Z=new iT(I,xt,M,X,C,be,z),he=new xE(P),me=new Tb(I),Ce=new lE(I,me),j=new yE(I,me,z,Ce),ne=new EE(I,j,me,Ce,z),N=new SE(I,C,Z),Ke=new uE(X),ve=new k_(P,he,xt,C,Ce,Ke),ke=new lT(P,X),Se=new W_,ye=new j_(xt),ut=new aE(P,he,M,ne,p,l),$e=new tT(P,ne,C),ae=new cT(I,z,C,M),ge=new cE(I,xt,z),te=new bE(I,xt,z),z.programs=ve.programs,P.capabilities=C,P.extensions=xt,P.properties=X,P.renderLists=Se,P.shadowMap=$e,P.state=M,P.info=z}ze(),x!==Ln&&(w=new TE(x,t.width,t.height,a,r,s));let Ne=new nf(P,I);this.xr=Ne,this.getContext=function(){return I},this.getContextAttributes=function(){return I.getContextAttributes()},this.forceContextLoss=function(){let E=xt.get("WEBGL_lose_context");E&&E.loseContext()},this.forceContextRestore=function(){let E=xt.get("WEBGL_lose_context");E&&E.restoreContext()},this.getPixelRatio=function(){return ie},this.setPixelRatio=function(E){E!==void 0&&(ie=E,this.setSize(J,$,!1))},this.getSize=function(E){return E.set(J,$)},this.setSize=function(E,H,q=!0){if(Ne.isPresenting){Xe("WebGLRenderer: Can't change size while VR device is presenting.");return}J=E,$=H,t.width=Math.floor(E*ie),t.height=Math.floor(H*ie),q===!0&&(t.style.width=E+"px",t.style.height=H+"px"),w!==null&&w.setSize(t.width,t.height),this.setViewport(0,0,E,H)},this.getDrawingBufferSize=function(E){return E.set(J*ie,$*ie).floor()},this.setDrawingBufferSize=function(E,H,q){J=E,$=H,ie=q,t.width=Math.floor(E*q),t.height=Math.floor(H*q),this.setViewport(0,0,E,H)},this.setEffects=function(E){if(x===Ln){et("WebGLRenderer: setEffects() requires outputBufferType set to HalfFloatType or FloatType.");return}if(E){for(let H=0;H<E.length;H++)if(E[H].isOutputPass===!0){Xe("WebGLRenderer: OutputPass is not needed in setEffects(). Tone mapping and color space conversion are applied automatically.");break}}w.setEffects(E||[])},this.getCurrentViewport=function(E){return E.copy(ue)},this.getViewport=function(E){return E.copy(Oe)},this.setViewport=function(E,H,q,V){E.isVector4?Oe.set(E.x,E.y,E.z,E.w):Oe.set(E,H,q,V),M.viewport(ue.copy(Oe).multiplyScalar(ie).round())},this.getScissor=function(E){return E.copy(St)},this.setScissor=function(E,H,q,V){E.isVector4?St.set(E.x,E.y,E.z,E.w):St.set(E,H,q,V),M.scissor(Te.copy(St).multiplyScalar(ie).round())},this.getScissorTest=function(){return Re},this.setScissorTest=function(E){M.setScissorTest(Re=E)},this.setOpaqueSort=function(E){Be=E},this.setTransparentSort=function(E){je=E},this.getClearColor=function(E){return E.copy(ut.getClearColor())},this.setClearColor=function(){ut.setClearColor(...arguments)},this.getClearAlpha=function(){return ut.getClearAlpha()},this.setClearAlpha=function(){ut.setClearAlpha(...arguments)},this.clear=function(E=!0,H=!0,q=!0){let V=0;if(E){let W=!1;if(ee!==null){let we=ee.texture.format;W=g.has(we)}if(W){let we=ee.texture.type,De=m.has(we),_e=ut.getClearColor(),Ue=ut.getClearAlpha(),Ge=_e.r,dt=_e.g,yt=_e.b;De?(y[0]=Ge,y[1]=dt,y[2]=yt,y[3]=Ue,I.clearBufferuiv(I.COLOR,0,y)):(S[0]=Ge,S[1]=dt,S[2]=yt,S[3]=Ue,I.clearBufferiv(I.COLOR,0,S))}else V|=I.COLOR_BUFFER_BIT}H&&(V|=I.DEPTH_BUFFER_BIT,this.state.buffers.depth.setMask(!0)),q&&(V|=I.STENCIL_BUFFER_BIT,this.state.buffers.stencil.setMask(4294967295)),V!==0&&I.clear(V)},this.clearColor=function(){this.clear(!0,!1,!1)},this.clearDepth=function(){this.clear(!1,!0,!1)},this.clearStencil=function(){this.clear(!1,!1,!0)},this.setNodesHandler=function(E){E.setRenderer(this),O=E},this.dispose=function(){t.removeEventListener("webglcontextlost",en,!1),t.removeEventListener("webglcontextrestored",Wt,!1),t.removeEventListener("webglcontextcreationerror",Ki,!1),ut.dispose(),Se.dispose(),ye.dispose(),X.dispose(),he.dispose(),ne.dispose(),Ce.dispose(),ae.dispose(),ve.dispose(),Ne.dispose(),Ne.removeEventListener("sessionstart",sp),Ne.removeEventListener("sessionend",op),ss.stop()};function en(E){E.preventDefault(),Bd("WebGLRenderer: Context Lost."),L=!0}function Wt(){Bd("WebGLRenderer: Context Restored."),L=!1;let E=z.autoReset,H=$e.enabled,q=$e.autoUpdate,V=$e.needsUpdate,W=$e.type;ze(),z.autoReset=E,$e.enabled=H,$e.autoUpdate=q,$e.needsUpdate=V,$e.type=W}function Ki(E){et("WebGLRenderer: A WebGL context could not be created. Reason: ",E.statusMessage)}function qi(E){let H=E.target;H.removeEventListener("dispose",qi),Vv(H)}function Vv(E){Wv(E),X.remove(E)}function Wv(E){let H=X.get(E).programs;H!==void 0&&(H.forEach(function(q){ve.releaseProgram(q)}),E.isShaderMaterial&&ve.releaseShaderCache(E))}this.renderBufferDirect=function(E,H,q,V,W,we){H===null&&(H=He);let De=W.isMesh&&W.matrixWorld.determinantAffine()<0,_e=Kv(E,H,q,V,W);M.setMaterial(V,De);let Ue=q.index,Ge=1;if(V.wireframe===!0){if(Ue=j.getWireframeAttribute(q),Ue===void 0)return;Ge=2}let dt=q.drawRange,yt=q.attributes.position,We=dt.start*Ge,Ot=(dt.start+dt.count)*Ge;we!==null&&(We=Math.max(We,we.start*Ge),Ot=Math.min(Ot,(we.start+we.count)*Ge)),Ue!==null?(We=Math.max(We,0),Ot=Math.min(Ot,Ue.count)):yt!=null&&(We=Math.max(We,0),Ot=Math.min(Ot,yt.count));let ln=Ot-We;if(ln<0||ln===1/0)return;Ce.setup(W,V,_e,q,Ue);let tn,zt=ge;if(Ue!==null&&(tn=me.get(Ue),zt=te,zt.setIndex(tn)),W.isMesh)V.wireframe===!0?(M.setLineWidth(V.wireframeLinewidth*rt()),zt.setMode(I.LINES)):zt.setMode(I.TRIANGLES);else if(W.isLine){let Nn=V.linewidth;Nn===void 0&&(Nn=1),M.setLineWidth(Nn*rt()),W.isLineSegments?zt.setMode(I.LINES):W.isLineLoop?zt.setMode(I.LINE_LOOP):zt.setMode(I.LINE_STRIP)}else W.isPoints?zt.setMode(I.POINTS):W.isSprite&&zt.setMode(I.TRIANGLES);if(W.isBatchedMesh)if(xt.get("WEBGL_multi_draw"))zt.renderMultiDraw(W._multiDrawStarts,W._multiDrawCounts,W._multiDrawCount);else{let Nn=W._multiDrawStarts,Ie=W._multiDrawCounts,hi=W._multiDrawCount,Rt=Ue?me.get(Ue).bytesPerElement:1,Ei=X.get(V).currentProgram.getUniforms();for(let Zi=0;Zi<hi;Zi++)Ei.setValue(I,"_gl_DrawID",Zi),zt.render(Nn[Zi]/Rt,Ie[Zi])}else if(W.isInstancedMesh)zt.renderInstances(We,ln,W.count);else if(q.isInstancedBufferGeometry){let Nn=q._maxInstanceCount!==void 0?q._maxInstanceCount:1/0,Ie=Math.min(q.instanceCount,Nn);zt.renderInstances(We,ln,Ie)}else zt.render(We,ln)};function rp(E,H,q){E.transparent===!0&&E.side===wn&&E.forceSinglePass===!1?(E.side=jn,E.needsUpdate=!0,dl(E,H,q),E.side=dr,E.needsUpdate=!0,dl(E,H,q),E.side=wn):dl(E,H,q)}this.compile=function(E,H,q=null){q===null&&(q=E),T=ye.get(q),T.init(H),b.push(T),q.traverseVisible(function(W){W.isLight&&W.layers.test(H.layers)&&(T.pushLight(W),W.castShadow&&T.pushShadow(W))}),E!==q&&E.traverseVisible(function(W){W.isLight&&W.layers.test(H.layers)&&(T.pushLight(W),W.castShadow&&T.pushShadow(W))}),T.setupLights();let V=new Set;return E.traverse(function(W){if(!(W.isMesh||W.isPoints||W.isLine||W.isSprite))return;let we=W.material;if(we)if(Array.isArray(we))for(let De=0;De<we.length;De++){let _e=we[De];rp(_e,q,W),V.add(_e)}else rp(we,q,W),V.add(we)}),T=b.pop(),V},this.compileAsync=function(E,H,q=null){let V=this.compile(E,H,q);return new Promise(W=>{function we(){if(V.forEach(function(De){X.get(De).currentProgram.isReady()&&V.delete(De)}),V.size===0){W(E);return}setTimeout(we,10)}xt.get("KHR_parallel_shader_compile")!==null?we():setTimeout(we,10)})};let Au=null;function Xv(E){Au&&Au(E)}function sp(){ss.stop()}function op(){ss.start()}let ss=new r0;ss.setAnimationLoop(Xv),typeof self<"u"&&ss.setContext(self),this.setAnimationLoop=function(E){Au=E,Ne.setAnimationLoop(E),E===null?ss.stop():ss.start()},Ne.addEventListener("sessionstart",sp),Ne.addEventListener("sessionend",op),this.render=function(E,H){if(H!==void 0&&H.isCamera!==!0){et("WebGLRenderer.render: camera is not an instance of THREE.Camera.");return}if(L===!0)return;O!==null&&O.renderStart(E,H);let q=Ne.enabled===!0&&Ne.isPresenting===!0,V=w!==null&&(ee===null||q)&&w.begin(P,ee);if(E.matrixWorldAutoUpdate===!0&&E.updateMatrixWorld(),H.parent===null&&H.matrixWorldAutoUpdate===!0&&H.updateMatrixWorld(),Ne.enabled===!0&&Ne.isPresenting===!0&&(w===null||w.isCompositing()===!1)&&(Ne.cameraAutoUpdate===!0&&Ne.updateCamera(H),H=Ne.getCamera()),E.isScene===!0&&E.onBeforeRender(P,E,H,ee),T=ye.get(E,b.length),T.init(H),T.state.textureUnits=Z.getTextureUnits(),b.push(T),fe.multiplyMatrices(H.projectionMatrix,H.matrixWorldInverse),Q.setFromProjectionMatrix(fe,Oi,H.reversedDepth),oe=this.localClippingEnabled,se=Ke.init(this.clippingPlanes,oe),A=Se.get(E,R.length),A.init(),R.push(A),Ne.enabled===!0&&Ne.isPresenting===!0){let De=P.xr.getDepthSensingMesh();De!==null&&Ru(De,H,-1/0,P.sortObjects)}Ru(E,H,0,P.sortObjects),A.finish(),P.sortObjects===!0&&A.sort(Be,je,H.reversedDepth),Qe=Ne.enabled===!1||Ne.isPresenting===!1||Ne.hasDepthSensing()===!1,Qe&&ut.addToRenderList(A,E),this.info.render.frame++,this.info.autoReset===!0&&this.info.reset(),se===!0&&Ke.beginShadows();let W=T.state.shadowsArray;if($e.render(W,E,H),se===!0&&Ke.endShadows(),(V&&w.hasRenderPass())===!1){let De=A.opaque,_e=A.transmissive;if(T.setupLights(),H.isArrayCamera){let Ue=H.cameras;if(_e.length>0)for(let Ge=0,dt=Ue.length;Ge<dt;Ge++){let yt=Ue[Ge];lp(De,_e,E,yt)}Qe&&ut.render(E);for(let Ge=0,dt=Ue.length;Ge<dt;Ge++){let yt=Ue[Ge];ap(A,E,yt,yt.viewport)}}else _e.length>0&&lp(De,_e,E,H),Qe&&ut.render(E),ap(A,E,H)}ee!==null&&k===0&&(Z.updateMultisampleRenderTarget(ee),Z.updateRenderTargetMipmap(ee)),V&&w.end(P),E.isScene===!0&&E.onAfterRender(P,E,H),Ce.resetDefaultState(),K=-1,pe=null,b.pop(),b.length>0?(T=b[b.length-1],Z.setTextureUnits(T.state.textureUnits),se===!0&&Ke.setGlobalState(P.clippingPlanes,T.state.camera)):T=null,R.pop(),R.length>0?A=R[R.length-1]:A=null,O!==null&&O.renderEnd()};function Ru(E,H,q,V){if(E.visible===!1)return;if(E.layers.test(H.layers)){if(E.isGroup)q=E.renderOrder;else if(E.isLOD)E.autoUpdate===!0&&E.update(H);else if(E.isLightProbeGrid)T.pushLightProbeGrid(E);else if(E.isLight)T.pushLight(E),E.castShadow&&T.pushShadow(E);else if(E.isSprite){if(!E.frustumCulled||Q.intersectsSprite(E)){V&&Ye.setFromMatrixPosition(E.matrixWorld).applyMatrix4(fe);let De=ne.update(E),_e=E.material;_e.visible&&A.push(E,De,_e,q,Ye.z,null)}}else if((E.isMesh||E.isLine||E.isPoints)&&(!E.frustumCulled||Q.intersectsObject(E))){let De=ne.update(E),_e=E.material;if(V&&(E.boundingSphere!==void 0?(E.boundingSphere===null&&E.computeBoundingSphere(),Ye.copy(E.boundingSphere.center)):(De.boundingSphere===null&&De.computeBoundingSphere(),Ye.copy(De.boundingSphere.center)),Ye.applyMatrix4(E.matrixWorld).applyMatrix4(fe)),Array.isArray(_e)){let Ue=De.groups;for(let Ge=0,dt=Ue.length;Ge<dt;Ge++){let yt=Ue[Ge],We=_e[yt.materialIndex];We&&We.visible&&A.push(E,De,We,q,Ye.z,yt)}}else _e.visible&&A.push(E,De,_e,q,Ye.z,null)}}let we=E.children;for(let De=0,_e=we.length;De<_e;De++)Ru(we[De],H,q,V)}function ap(E,H,q,V){let{opaque:W,transmissive:we,transparent:De}=E;T.setupLightsView(q),se===!0&&Ke.setGlobalState(P.clippingPlanes,q),V&&M.viewport(ue.copy(V)),W.length>0&&ul(W,H,q),we.length>0&&ul(we,H,q),De.length>0&&ul(De,H,q),M.buffers.depth.setTest(!0),M.buffers.depth.setMask(!0),M.buffers.color.setMask(!0),M.setPolygonOffset(!1)}function lp(E,H,q,V){if((q.isScene===!0?q.overrideMaterial:null)!==null)return;if(T.state.transmissionRenderTarget[V.id]===void 0){let We=xt.has("EXT_color_buffer_half_float")||xt.has("EXT_color_buffer_float");T.state.transmissionRenderTarget[V.id]=new Nt(1,1,{generateMipmaps:!0,type:We?Kt:Ln,minFilter:er,samples:Math.max(4,C.samples),stencilBuffer:s,resolveDepthBuffer:!1,resolveStencilBuffer:!1,colorSpace:Mt.workingColorSpace})}let we=T.state.transmissionRenderTarget[V.id],De=V.viewport||ue;we.setSize(De.z*P.transmissionResolutionScale,De.w*P.transmissionResolutionScale);let _e=P.getRenderTarget(),Ue=P.getActiveCubeFace(),Ge=P.getActiveMipmapLevel();P.setRenderTarget(we),P.getClearColor(Ft),Ze=P.getClearAlpha(),Ze<1&&P.setClearColor(16777215,.5),P.clear(),Qe&&ut.render(q);let dt=P.toneMapping;P.toneMapping=Gi;let yt=V.viewport;if(V.viewport!==void 0&&(V.viewport=void 0),T.setupLightsView(V),se===!0&&Ke.setGlobalState(P.clippingPlanes,V),ul(E,q,V),Z.updateMultisampleRenderTarget(we),Z.updateRenderTargetMipmap(we),xt.has("WEBGL_multisampled_render_to_texture")===!1){let We=!1;for(let Ot=0,ln=H.length;Ot<ln;Ot++){let tn=H[Ot],{object:zt,geometry:Nn,material:Ie,group:hi}=tn;if(Ie.side===wn&&zt.layers.test(V.layers)){let Rt=Ie.side;Ie.side=jn,Ie.needsUpdate=!0,cp(zt,q,V,Nn,Ie,hi),Ie.side=Rt,Ie.needsUpdate=!0,We=!0}}We===!0&&(Z.updateMultisampleRenderTarget(we),Z.updateRenderTargetMipmap(we))}P.setRenderTarget(_e,Ue,Ge),P.setClearColor(Ft,Ze),yt!==void 0&&(V.viewport=yt),P.toneMapping=dt}function ul(E,H,q){let V=H.isScene===!0?H.overrideMaterial:null;for(let W=0,we=E.length;W<we;W++){let De=E[W],{object:_e,geometry:Ue,group:Ge}=De,dt=De.material;dt.allowOverride===!0&&V!==null&&(dt=V),_e.layers.test(q.layers)&&cp(_e,H,q,Ue,dt,Ge)}}function cp(E,H,q,V,W,we){E.onBeforeRender(P,H,q,V,W,we),E.modelViewMatrix.multiplyMatrices(q.matrixWorldInverse,E.matrixWorld),E.normalMatrix.getNormalMatrix(E.modelViewMatrix),W.onBeforeRender(P,H,q,V,E,we),W.transparent===!0&&W.side===wn&&W.forceSinglePass===!1?(W.side=jn,W.needsUpdate=!0,P.renderBufferDirect(q,H,V,W,E,we),W.side=dr,W.needsUpdate=!0,P.renderBufferDirect(q,H,V,W,E,we),W.side=wn):P.renderBufferDirect(q,H,V,W,E,we),E.onAfterRender(P,H,q,V,W,we)}function dl(E,H,q){H.isScene!==!0&&(H=He);let V=X.get(E),W=T.state.lights,we=T.state.shadowsArray,De=W.state.version,_e=ve.getParameters(E,W.state,we,H,q,T.state.lightProbeGridArray),Ue=ve.getProgramCacheKey(_e),Ge=V.programs;V.environment=E.isMeshStandardMaterial||E.isMeshLambertMaterial||E.isMeshPhongMaterial?H.environment:null,V.fog=H.fog;let dt=E.isMeshStandardMaterial||E.isMeshLambertMaterial&&!E.envMap||E.isMeshPhongMaterial&&!E.envMap;V.envMap=he.get(E.envMap||V.environment,dt),V.envMapRotation=V.environment!==null&&E.envMap===null?H.environmentRotation:E.envMapRotation,Ge===void 0&&(E.addEventListener("dispose",qi),Ge=new Map,V.programs=Ge);let yt=Ge.get(Ue);if(yt!==void 0){if(V.currentProgram===yt&&V.lightsStateVersion===De)return up(E,_e),yt}else _e.uniforms=ve.getUniforms(E),O!==null&&E.isNodeMaterial&&O.build(E,q,_e),E.onBeforeCompile(_e,P),yt=ve.acquireProgram(_e,Ue),Ge.set(Ue,yt),V.uniforms=_e.uniforms;let We=V.uniforms;return(!E.isShaderMaterial&&!E.isRawShaderMaterial||E.clipping===!0)&&(We.clippingPlanes=Ke.uniform),up(E,_e),V.needsLights=Zv(E),V.lightsStateVersion=De,V.needsLights&&(We.ambientLightColor.value=W.state.ambient,We.lightProbe.value=W.state.probe,We.directionalLights.value=W.state.directional,We.directionalLightShadows.value=W.state.directionalShadow,We.spotLights.value=W.state.spot,We.spotLightShadows.value=W.state.spotShadow,We.rectAreaLights.value=W.state.rectArea,We.ltc_1.value=W.state.rectAreaLTC1,We.ltc_2.value=W.state.rectAreaLTC2,We.pointLights.value=W.state.point,We.pointLightShadows.value=W.state.pointShadow,We.hemisphereLights.value=W.state.hemi,We.directionalShadowMatrix.value=W.state.directionalShadowMatrix,We.spotLightMatrix.value=W.state.spotLightMatrix,We.spotLightMap.value=W.state.spotLightMap,We.pointShadowMatrix.value=W.state.pointShadowMatrix),V.lightProbeGrid=T.state.lightProbeGridArray.length>0,V.currentProgram=yt,V.uniformsList=null,yt}function hp(E){if(E.uniformsList===null){let H=E.currentProgram.getUniforms();E.uniformsList=go.seqWithValue(H.seq,E.uniforms)}return E.uniformsList}function up(E,H){let q=X.get(E);q.outputColorSpace=H.outputColorSpace,q.batching=H.batching,q.batchingColor=H.batchingColor,q.instancing=H.instancing,q.instancingColor=H.instancingColor,q.instancingMorph=H.instancingMorph,q.skinning=H.skinning,q.morphTargets=H.morphTargets,q.morphNormals=H.morphNormals,q.morphColors=H.morphColors,q.morphTargetsCount=H.morphTargetsCount,q.numClippingPlanes=H.numClippingPlanes,q.numIntersection=H.numClipIntersection,q.vertexAlphas=H.vertexAlphas,q.vertexTangents=H.vertexTangents,q.toneMapping=H.toneMapping}function Yv(E,H){if(E.length===0)return null;if(E.length===1)return E[0].texture!==null?E[0]:null;v.setFromMatrixPosition(H.matrixWorld);for(let q=0,V=E.length;q<V;q++){let W=E[q];if(W.texture!==null&&W.boundingBox.containsPoint(v))return W}return null}function Kv(E,H,q,V,W){H.isScene!==!0&&(H=He),Z.resetTextureUnits();let we=H.fog,De=V.isMeshStandardMaterial||V.isMeshLambertMaterial||V.isMeshPhongMaterial?H.environment:null,_e=ee===null?P.outputColorSpace:ee.isXRRenderTarget===!0?ee.texture.colorSpace:Mt.workingColorSpace,Ue=V.isMeshStandardMaterial||V.isMeshLambertMaterial&&!V.envMap||V.isMeshPhongMaterial&&!V.envMap,Ge=he.get(V.envMap||De,Ue),dt=V.vertexColors===!0&&!!q.attributes.color&&q.attributes.color.itemSize===4,yt=!!q.attributes.tangent&&(!!V.normalMap||V.anisotropy>0),We=!!q.morphAttributes.position,Ot=!!q.morphAttributes.normal,ln=!!q.morphAttributes.color,tn=Gi;V.toneMapped&&(ee===null||ee.isXRRenderTarget===!0)&&(tn=P.toneMapping);let zt=q.morphAttributes.position||q.morphAttributes.normal||q.morphAttributes.color,Nn=zt!==void 0?zt.length:0,Ie=X.get(V),hi=T.state.lights;if(se===!0&&(oe===!0||E!==pe)){let Xt=E===pe&&V.id===K;Ke.setState(V,E,Xt)}let Rt=!1;V.version===Ie.__version?(Ie.needsLights&&Ie.lightsStateVersion!==hi.state.version||Ie.outputColorSpace!==_e||W.isBatchedMesh&&Ie.batching===!1||!W.isBatchedMesh&&Ie.batching===!0||W.isBatchedMesh&&Ie.batchingColor===!0&&W.colorTexture===null||W.isBatchedMesh&&Ie.batchingColor===!1&&W.colorTexture!==null||W.isInstancedMesh&&Ie.instancing===!1||!W.isInstancedMesh&&Ie.instancing===!0||W.isSkinnedMesh&&Ie.skinning===!1||!W.isSkinnedMesh&&Ie.skinning===!0||W.isInstancedMesh&&Ie.instancingColor===!0&&W.instanceColor===null||W.isInstancedMesh&&Ie.instancingColor===!1&&W.instanceColor!==null||W.isInstancedMesh&&Ie.instancingMorph===!0&&W.morphTexture===null||W.isInstancedMesh&&Ie.instancingMorph===!1&&W.morphTexture!==null||Ie.envMap!==Ge||V.fog===!0&&Ie.fog!==we||Ie.numClippingPlanes!==void 0&&(Ie.numClippingPlanes!==Ke.numPlanes||Ie.numIntersection!==Ke.numIntersection)||Ie.vertexAlphas!==dt||Ie.vertexTangents!==yt||Ie.morphTargets!==We||Ie.morphNormals!==Ot||Ie.morphColors!==ln||Ie.toneMapping!==tn||Ie.morphTargetsCount!==Nn||!!Ie.lightProbeGrid!=T.state.lightProbeGridArray.length>0)&&(Rt=!0):(Rt=!0,Ie.__version=V.version);let Ei=Ie.currentProgram;Rt===!0&&(Ei=dl(V,H,W),O&&V.isNodeMaterial&&O.onUpdateProgram(V,Ei,Ie));let Zi=!1,Er=!1,Hs=!1,kt=Ei.getUniforms(),cn=Ie.uniforms;if(M.useProgram(Ei.program)&&(Zi=!0,Er=!0,Hs=!0),V.id!==K&&(K=V.id,Er=!0),Ie.needsLights){let Xt=Yv(T.state.lightProbeGridArray,W);Ie.lightProbeGrid!==Xt&&(Ie.lightProbeGrid=Xt,Er=!0)}if(Zi||pe!==E){M.buffers.depth.getReversed()&&E.reversedDepth!==!0&&(E._reversedDepth=!0,E.updateProjectionMatrix()),kt.setValue(I,"projectionMatrix",E.projectionMatrix),kt.setValue(I,"viewMatrix",E.matrixWorldInverse);let Tr=kt.map.cameraPosition;Tr!==void 0&&Tr.setValue(I,xe.setFromMatrixPosition(E.matrixWorld)),C.logarithmicDepthBuffer&&kt.setValue(I,"logDepthBufFC",2/(Math.log(E.far+1)/Math.LN2)),(V.isMeshPhongMaterial||V.isMeshToonMaterial||V.isMeshLambertMaterial||V.isMeshBasicMaterial||V.isMeshStandardMaterial||V.isShaderMaterial)&&kt.setValue(I,"isOrthographic",E.isOrthographicCamera===!0),pe!==E&&(pe=E,Er=!0,Hs=!0)}if(Ie.needsLights&&(hi.state.directionalShadowMap.length>0&&kt.setValue(I,"directionalShadowMap",hi.state.directionalShadowMap,Z),hi.state.spotShadowMap.length>0&&kt.setValue(I,"spotShadowMap",hi.state.spotShadowMap,Z),hi.state.pointShadowMap.length>0&&kt.setValue(I,"pointShadowMap",hi.state.pointShadowMap,Z)),W.isSkinnedMesh){kt.setOptional(I,W,"bindMatrix"),kt.setOptional(I,W,"bindMatrixInverse");let Xt=W.skeleton;Xt&&(Xt.boneTexture===null&&Xt.computeBoneTexture(),kt.setValue(I,"boneTexture",Xt.boneTexture,Z))}W.isBatchedMesh&&(kt.setOptional(I,W,"batchingTexture"),kt.setValue(I,"batchingTexture",W._matricesTexture,Z),kt.setOptional(I,W,"batchingIdTexture"),kt.setValue(I,"batchingIdTexture",W._indirectTexture,Z),kt.setOptional(I,W,"batchingColorTexture"),W._colorsTexture!==null&&kt.setValue(I,"batchingColorTexture",W._colorsTexture,Z));let _r=q.morphAttributes;if((_r.position!==void 0||_r.normal!==void 0||_r.color!==void 0)&&N.update(W,q,Ei),(Er||Ie.receiveShadow!==W.receiveShadow)&&(Ie.receiveShadow=W.receiveShadow,kt.setValue(I,"receiveShadow",W.receiveShadow)),(V.isMeshStandardMaterial||V.isMeshLambertMaterial||V.isMeshPhongMaterial)&&V.envMap===null&&H.environment!==null&&(cn.envMapIntensity.value=H.environmentIntensity),cn.dfgLUT!==void 0&&(cn.dfgLUT.value=uT()),Er){if(kt.setValue(I,"toneMappingExposure",P.toneMappingExposure),Ie.needsLights&&qv(cn,Hs),we&&V.fog===!0&&ke.refreshFogUniforms(cn,we),ke.refreshMaterialUniforms(cn,V,ie,$,T.state.transmissionRenderTarget[E.id]),Ie.needsLights&&Ie.lightProbeGrid){let Xt=Ie.lightProbeGrid;cn.probesSH.value=Xt.texture,cn.probesMin.value.copy(Xt.boundingBox.min),cn.probesMax.value.copy(Xt.boundingBox.max),cn.probesResolution.value.copy(Xt.resolution)}go.upload(I,hp(Ie),cn,Z)}if(V.isShaderMaterial&&V.uniformsNeedUpdate===!0&&(go.upload(I,hp(Ie),cn,Z),V.uniformsNeedUpdate=!1),V.isSpriteMaterial&&kt.setValue(I,"center",W.center),kt.setValue(I,"modelViewMatrix",W.modelViewMatrix),kt.setValue(I,"normalMatrix",W.normalMatrix),kt.setValue(I,"modelMatrix",W.matrixWorld),V.uniformsGroups!==void 0){let Xt=V.uniformsGroups;for(let Tr=0,zs=Xt.length;Tr<zs;Tr++){let dp=Xt[Tr];ae.update(dp,Ei),ae.bind(dp,Ei)}}return Ei}function qv(E,H){E.ambientLightColor.needsUpdate=H,E.lightProbe.needsUpdate=H,E.directionalLights.needsUpdate=H,E.directionalLightShadows.needsUpdate=H,E.pointLights.needsUpdate=H,E.pointLightShadows.needsUpdate=H,E.spotLights.needsUpdate=H,E.spotLightShadows.needsUpdate=H,E.rectAreaLights.needsUpdate=H,E.hemisphereLights.needsUpdate=H}function Zv(E){return E.isMeshLambertMaterial||E.isMeshToonMaterial||E.isMeshPhongMaterial||E.isMeshStandardMaterial||E.isShadowMaterial||E.isShaderMaterial&&E.lights===!0}this.getActiveCubeFace=function(){return G},this.getActiveMipmapLevel=function(){return k},this.getRenderTarget=function(){return ee},this.setRenderTargetTextures=function(E,H,q){let V=X.get(E);V.__autoAllocateDepthBuffer=E.resolveDepthBuffer===!1,V.__autoAllocateDepthBuffer===!1&&(V.__useRenderToTexture=!1),X.get(E.texture).__webglTexture=H,X.get(E.depthTexture).__webglTexture=V.__autoAllocateDepthBuffer?void 0:q,V.__hasExternalTextures=!0},this.setRenderTargetFramebuffer=function(E,H){let q=X.get(E);q.__webglFramebuffer=H,q.__useDefaultFramebuffer=H===void 0},this.setRenderTarget=function(E,H=0,q=0){ee=E,G=H,k=q;let V=null,W=!1,we=!1;if(E){let _e=X.get(E);if(_e.__useDefaultFramebuffer!==void 0){M.bindFramebuffer(I.FRAMEBUFFER,_e.__webglFramebuffer),ue.copy(E.viewport),Te.copy(E.scissor),ht=E.scissorTest,M.viewport(ue),M.scissor(Te),M.setScissorTest(ht),K=-1;return}else if(_e.__webglFramebuffer===void 0)Z.setupRenderTarget(E);else if(_e.__hasExternalTextures)Z.rebindTextures(E,X.get(E.texture).__webglTexture,X.get(E.depthTexture).__webglTexture);else if(E.depthBuffer){let dt=E.depthTexture;if(_e.__boundDepthTexture!==dt){if(dt!==null&&X.has(dt)&&(E.width!==dt.image.width||E.height!==dt.image.height))throw new Error("THREE.WebGLRenderer: Attached DepthTexture is initialized to the incorrect size.");Z.setupDepthRenderbuffer(E)}}let Ue=E.texture;(Ue.isData3DTexture||Ue.isDataArrayTexture||Ue.isCompressedArrayTexture)&&(we=!0);let Ge=X.get(E).__webglFramebuffer;E.isWebGLCubeRenderTarget?(Array.isArray(Ge[H])?V=Ge[H][q]:V=Ge[H],W=!0):E.samples>0&&Z.useMultisampledRTT(E)===!1?V=X.get(E).__webglMultisampledFramebuffer:Array.isArray(Ge)?V=Ge[q]:V=Ge,ue.copy(E.viewport),Te.copy(E.scissor),ht=E.scissorTest}else ue.copy(Oe).multiplyScalar(ie).floor(),Te.copy(St).multiplyScalar(ie).floor(),ht=Re;if(q!==0&&(V=D),M.bindFramebuffer(I.FRAMEBUFFER,V)&&M.drawBuffers(E,V),M.viewport(ue),M.scissor(Te),M.setScissorTest(ht),W){let _e=X.get(E.texture);I.framebufferTexture2D(I.FRAMEBUFFER,I.COLOR_ATTACHMENT0,I.TEXTURE_CUBE_MAP_POSITIVE_X+H,_e.__webglTexture,q)}else if(we){let _e=H;for(let Ue=0;Ue<E.textures.length;Ue++){let Ge=X.get(E.textures[Ue]);I.framebufferTextureLayer(I.FRAMEBUFFER,I.COLOR_ATTACHMENT0+Ue,Ge.__webglTexture,q,_e)}}else if(E!==null&&q!==0){let _e=X.get(E.texture);I.framebufferTexture2D(I.FRAMEBUFFER,I.COLOR_ATTACHMENT0,I.TEXTURE_2D,_e.__webglTexture,q)}K=-1},this.readRenderTargetPixels=function(E,H,q,V,W,we,De,_e=0){if(!(E&&E.isWebGLRenderTarget)){et("WebGLRenderer.readRenderTargetPixels: renderTarget is not THREE.WebGLRenderTarget.");return}let Ue=X.get(E).__webglFramebuffer;if(E.isWebGLCubeRenderTarget&&De!==void 0&&(Ue=Ue[De]),Ue){M.bindFramebuffer(I.FRAMEBUFFER,Ue);try{let Ge=E.textures[_e],dt=Ge.format,yt=Ge.type;if(E.textures.length>1&&I.readBuffer(I.COLOR_ATTACHMENT0+_e),!C.textureFormatReadable(dt)){et("WebGLRenderer.readRenderTargetPixels: renderTarget is not in RGBA or implementation defined format.");return}if(!C.textureTypeReadable(yt)){et("WebGLRenderer.readRenderTargetPixels: renderTarget is not in UnsignedByteType or implementation defined type.");return}H>=0&&H<=E.width-V&&q>=0&&q<=E.height-W&&I.readPixels(H,q,V,W,be.convert(dt),be.convert(yt),we)}finally{let Ge=ee!==null?X.get(ee).__webglFramebuffer:null;M.bindFramebuffer(I.FRAMEBUFFER,Ge)}}},this.readRenderTargetPixelsAsync=async function(E,H,q,V,W,we,De,_e=0){if(!(E&&E.isWebGLRenderTarget))throw new Error("THREE.WebGLRenderer.readRenderTargetPixels: renderTarget is not THREE.WebGLRenderTarget.");let Ue=X.get(E).__webglFramebuffer;if(E.isWebGLCubeRenderTarget&&De!==void 0&&(Ue=Ue[De]),Ue)if(H>=0&&H<=E.width-V&&q>=0&&q<=E.height-W){M.bindFramebuffer(I.FRAMEBUFFER,Ue);let Ge=E.textures[_e],dt=Ge.format,yt=Ge.type;if(E.textures.length>1&&I.readBuffer(I.COLOR_ATTACHMENT0+_e),!C.textureFormatReadable(dt))throw new Error("THREE.WebGLRenderer.readRenderTargetPixelsAsync: renderTarget is not in RGBA or implementation defined format.");if(!C.textureTypeReadable(yt))throw new Error("THREE.WebGLRenderer.readRenderTargetPixelsAsync: renderTarget is not in UnsignedByteType or implementation defined type.");let We=I.createBuffer();I.bindBuffer(I.PIXEL_PACK_BUFFER,We),I.bufferData(I.PIXEL_PACK_BUFFER,we.byteLength,I.STREAM_READ),I.readPixels(H,q,V,W,be.convert(dt),be.convert(yt),0);let Ot=ee!==null?X.get(ee).__webglFramebuffer:null;M.bindFramebuffer(I.FRAMEBUFFER,Ot);let ln=I.fenceSync(I.SYNC_GPU_COMMANDS_COMPLETE,0);return I.flush(),await Rm(I,ln,4),I.bindBuffer(I.PIXEL_PACK_BUFFER,We),I.getBufferSubData(I.PIXEL_PACK_BUFFER,0,we),I.deleteBuffer(We),I.deleteSync(ln),we}else throw new Error("THREE.WebGLRenderer.readRenderTargetPixelsAsync: requested read bounds are out of range.")},this.copyFramebufferToTexture=function(E,H=null,q=0){let V=Math.pow(2,-q),W=Math.floor(E.image.width*V),we=Math.floor(E.image.height*V),De=H!==null?H.x:0,_e=H!==null?H.y:0;Z.setTexture2D(E,0),I.copyTexSubImage2D(I.TEXTURE_2D,q,0,0,De,_e,W,we),M.unbindTexture()},this.copyTextureToTexture=function(E,H,q=null,V=null,W=0,we=0){let De,_e,Ue,Ge,dt,yt,We,Ot,ln,tn=E.isCompressedTexture?E.mipmaps[we]:E.image;if(q!==null)De=q.max.x-q.min.x,_e=q.max.y-q.min.y,Ue=q.isBox3?q.max.z-q.min.z:1,Ge=q.min.x,dt=q.min.y,yt=q.isBox3?q.min.z:0;else{let cn=Math.pow(2,-W);De=Math.floor(tn.width*cn),_e=Math.floor(tn.height*cn),E.isDataArrayTexture?Ue=tn.depth:E.isData3DTexture?Ue=Math.floor(tn.depth*cn):Ue=1,Ge=0,dt=0,yt=0}V!==null?(We=V.x,Ot=V.y,ln=V.z):(We=0,Ot=0,ln=0);let zt=be.convert(H.format),Nn=be.convert(H.type),Ie;H.isData3DTexture?(Z.setTexture3D(H,0),Ie=I.TEXTURE_3D):H.isDataArrayTexture||H.isCompressedArrayTexture?(Z.setTexture2DArray(H,0),Ie=I.TEXTURE_2D_ARRAY):(Z.setTexture2D(H,0),Ie=I.TEXTURE_2D),M.activeTexture(I.TEXTURE0),M.pixelStorei(I.UNPACK_FLIP_Y_WEBGL,H.flipY),M.pixelStorei(I.UNPACK_PREMULTIPLY_ALPHA_WEBGL,H.premultiplyAlpha),M.pixelStorei(I.UNPACK_ALIGNMENT,H.unpackAlignment);let hi=M.getParameter(I.UNPACK_ROW_LENGTH),Rt=M.getParameter(I.UNPACK_IMAGE_HEIGHT),Ei=M.getParameter(I.UNPACK_SKIP_PIXELS),Zi=M.getParameter(I.UNPACK_SKIP_ROWS),Er=M.getParameter(I.UNPACK_SKIP_IMAGES);M.pixelStorei(I.UNPACK_ROW_LENGTH,tn.width),M.pixelStorei(I.UNPACK_IMAGE_HEIGHT,tn.height),M.pixelStorei(I.UNPACK_SKIP_PIXELS,Ge),M.pixelStorei(I.UNPACK_SKIP_ROWS,dt),M.pixelStorei(I.UNPACK_SKIP_IMAGES,yt);let Hs=E.isDataArrayTexture||E.isData3DTexture,kt=H.isDataArrayTexture||H.isData3DTexture;if(E.isDepthTexture){let cn=X.get(E),_r=X.get(H),Xt=X.get(cn.__renderTarget),Tr=X.get(_r.__renderTarget);M.bindFramebuffer(I.READ_FRAMEBUFFER,Xt.__webglFramebuffer),M.bindFramebuffer(I.DRAW_FRAMEBUFFER,Tr.__webglFramebuffer);for(let zs=0;zs<Ue;zs++)Hs&&(I.framebufferTextureLayer(I.READ_FRAMEBUFFER,I.COLOR_ATTACHMENT0,X.get(E).__webglTexture,W,yt+zs),I.framebufferTextureLayer(I.DRAW_FRAMEBUFFER,I.COLOR_ATTACHMENT0,X.get(H).__webglTexture,we,ln+zs)),I.blitFramebuffer(Ge,dt,De,_e,We,Ot,De,_e,I.DEPTH_BUFFER_BIT,I.NEAREST);M.bindFramebuffer(I.READ_FRAMEBUFFER,null),M.bindFramebuffer(I.DRAW_FRAMEBUFFER,null)}else if(W!==0||E.isRenderTargetTexture||X.has(E)){let cn=X.get(E),_r=X.get(H);M.bindFramebuffer(I.READ_FRAMEBUFFER,U),M.bindFramebuffer(I.DRAW_FRAMEBUFFER,F);for(let Xt=0;Xt<Ue;Xt++)Hs?I.framebufferTextureLayer(I.READ_FRAMEBUFFER,I.COLOR_ATTACHMENT0,cn.__webglTexture,W,yt+Xt):I.framebufferTexture2D(I.READ_FRAMEBUFFER,I.COLOR_ATTACHMENT0,I.TEXTURE_2D,cn.__webglTexture,W),kt?I.framebufferTextureLayer(I.DRAW_FRAMEBUFFER,I.COLOR_ATTACHMENT0,_r.__webglTexture,we,ln+Xt):I.framebufferTexture2D(I.DRAW_FRAMEBUFFER,I.COLOR_ATTACHMENT0,I.TEXTURE_2D,_r.__webglTexture,we),W!==0?I.blitFramebuffer(Ge,dt,De,_e,We,Ot,De,_e,I.COLOR_BUFFER_BIT,I.NEAREST):kt?I.copyTexSubImage3D(Ie,we,We,Ot,ln+Xt,Ge,dt,De,_e):I.copyTexSubImage2D(Ie,we,We,Ot,Ge,dt,De,_e);M.bindFramebuffer(I.READ_FRAMEBUFFER,null),M.bindFramebuffer(I.DRAW_FRAMEBUFFER,null)}else kt?E.isDataTexture||E.isData3DTexture?I.texSubImage3D(Ie,we,We,Ot,ln,De,_e,Ue,zt,Nn,tn.data):H.isCompressedArrayTexture?I.compressedTexSubImage3D(Ie,we,We,Ot,ln,De,_e,Ue,zt,tn.data):I.texSubImage3D(Ie,we,We,Ot,ln,De,_e,Ue,zt,Nn,tn):E.isDataTexture?I.texSubImage2D(I.TEXTURE_2D,we,We,Ot,De,_e,zt,Nn,tn.data):E.isCompressedTexture?I.compressedTexSubImage2D(I.TEXTURE_2D,we,We,Ot,tn.width,tn.height,zt,tn.data):I.texSubImage2D(I.TEXTURE_2D,we,We,Ot,De,_e,zt,Nn,tn);M.pixelStorei(I.UNPACK_ROW_LENGTH,hi),M.pixelStorei(I.UNPACK_IMAGE_HEIGHT,Rt),M.pixelStorei(I.UNPACK_SKIP_PIXELS,Ei),M.pixelStorei(I.UNPACK_SKIP_ROWS,Zi),M.pixelStorei(I.UNPACK_SKIP_IMAGES,Er),we===0&&H.generateMipmaps&&I.generateMipmap(Ie),M.unbindTexture()},this.initRenderTarget=function(E){X.get(E).__webglFramebuffer===void 0&&Z.setupRenderTarget(E)},this.initTexture=function(E){E.isCubeTexture?Z.setTextureCube(E,0):E.isData3DTexture?Z.setTexture3D(E,0):E.isDataArrayTexture||E.isCompressedArrayTexture?Z.setTexture2DArray(E,0):Z.setTexture2D(E,0),M.unbindTexture()},this.resetState=function(){G=0,k=0,ee=null,M.reset(),Ce.reset()},typeof __THREE_DEVTOOLS__<"u"&&__THREE_DEVTOOLS__.dispatchEvent(new CustomEvent("observe",{detail:this}))}get coordinateSystem(){return Oi}get outputColorSpace(){return this._outputColorSpace}set outputColorSpace(e){this._outputColorSpace=e;let t=this.getContext();t.drawingBufferColorSpace=Mt._getDrawingBufferColorSpace(e),t.unpackColorSpace=Mt._getUnpackColorSpace()}};var u0="kick",d0="snare",f0=i=>null;var p0=i=>null;var vo={machiBoardPulse:"machi.boardPulse",machiNeonPulse:"machi.neonPulse",machiScreenFlash:"machi.screenFlash",machiRipple:"machi.ripple"},m0=()=>!1;var Ua=i=>0,g0=()=>!1,x0=(i,e)=>[],v0=()=>1,y0=()=>!1;var b0=i=>[];var M0=i=>null;var S0=i=>"system-ui, sans-serif",E0=i=>400;var _0=i=>1;var _s=3,qt={neon:{attack:.4,fall:1.5,lift:.2,contrast:.2,downbeat:1.2},lightbox:.3,warm:{attack:.6,fall:2.2,lift:.08},bloom:.1,ripple:{speed:6.5,life:1.3,max:4,floor:.3,gap:.33,thump:.55,thumpDecay:.14,wet:[.1,.6]},screen:{attack:.25,fall:1.15,max:4,floor:.4,gap:.35},steady:{period:.75,beatsPerBar:4,neon:.8,screen:.6}},R0=()=>({neonGroups:new Float32Array(_s).fill(1),neon:1,warm:1,bloom:1,thump:0,swellAt:new Float32Array(qt.screen.max).fill(.5),swellAmp:new Float32Array(qt.screen.max)}),C0=i=>(i.neonGroups.fill(1),i.neon=1,i.warm=1,i.bloom=1,i.thump=0,i.swellAt.fill(.5),i.swellAmp.fill(0),i),kn=(i,e)=>i.neonGroups[e%_s],bo=(i,e)=>1+qt.lightbox*(kn(i,e)-1),Eh=(i,e,t)=>{if(i<0||i>=e+t)return 0;if(i<e){let r=i/e;return r*r*(3-2*r)}let n=(i-e)/t;return 1-n*n*(3-2*n)},P0=i=>{let[e,t]=qt.ripple.wet,n=Math.min(1,Math.max(0,(i-e)/(t-e)));return n*n*(3-2*n)},rf=(i,e,t)=>{let n=0,r=i;for(;n<r;){let s=n+r>>1;e(s)<=t?n=s+1:r=s}return n-1},yo=new Float32Array(_s),L0=()=>Math.max(qt.neon.attack+qt.neon.fall,qt.warm.attack+qt.warm.fall),I0=(i,e,t,n,r)=>{let{neon:s,warm:o}=qt,a=n?Math.max(0,.4+.9*(n.mid+n.high)):1,l=i%_s,c=t*a*(r?s.downbeat:1)*Eh(e,s.attack,s.fall);if(yo[l]=Math.max(yo[l],c),!r)return 0;let h=n?Math.max(0,.4+1.8*n.low):1;return t*h*Eh(e,o.attack,o.fall)},D0=(i,e,t)=>{let{neon:n,warm:r}=qt,s=0;for(let o=0;o<_s;o+=1)s+=yo[o];s/=_s;for(let o=0;o<_s;o+=1){let a=yo[o];t.neonGroups[o]=Math.max(0,1+i*(n.lift*a+n.contrast*(a-s)))}return t.neon=1+i*n.lift*s,t.warm=1+i*r.lift*e,t.bloom=1+i*qt.bloom*s,t},B0=i=>{i.neonGroups.fill(1),i.neon=1,i.warm=1,i.bloom=1},F0=(i,e,t,n,r)=>{if(B0(r),!i.length||t<=0)return r;let s=L0();yo.fill(0);let o=0;for(let a=rf(i.length,l=>i[l].t,e);a>=0;a-=1){let l=i[a],c=e-l.t;if(c>=s)break;let h=_0(l,n);h<=0||(o=Math.max(o,I0(a,c,h,l.tone,l.kind==="downbeat")))}return D0(t,o,r)},N0=(i,e,t)=>{if(B0(t),e<=0||i<0)return t;let{period:n,beatsPerBar:r,neon:s}=qt.steady,o=L0();yo.fill(0);let a=0;for(let l=Math.floor(i/n);l>=0;l-=1){let c=i-l*n;if(c>=o)break;a=Math.max(a,I0(l,c,1,void 0,l%r===0))}return D0(e*s,a,t)},O0=(i,e)=>i&&(i.until===void 0||e<i.until)?i:null,T0=new WeakMap,dT=(i,e,t,n)=>{let r=T0.get(i);r||(r=new Map,T0.set(i,r));let s=`${e}:${t}:${n}`,o=r.get(s);if(!o){o=new Uint8Array(i.times.length);let a=Number.NEGATIVE_INFINITY;for(let l=0;l<i.times.length;l+=1){let c=i.times[l];i.kinds[l]!==e||i.strengths[l]<t||c-a<n||(a=c,o[l]=1)}r.set(s,o)}return o},U0=(i,e,t,n,r,s,o)=>{let a=dT(i,t,n,r),l=d=>i.times[d],c=rf(i.times.length,l,e),h=0;for(let d=rf(i.times.length,l,e-s)+1;d<=c;d+=1)a[d]&&(o[h%o.length]=d,h+=1);return h},w0=new Int32Array(qt.ripple.max),A0=new Int32Array(qt.screen.max),sf=(i,e,t,n)=>{let{life:r,max:s,floor:o,gap:a,thump:l,thumpDecay:c}=qt.ripple;for(let u=0;u<s;u+=1)n[u*2]=-1,n[u*2+1]=0;if(!i||t<=0)return 0;let h=U0(i,e,u0,o,a,r,w0),d=0;for(let u=0;u<Math.min(h,s);u+=1){let f=w0[(h-1-u)%s],p=e-i.times[f],x=t*i.strengths[f];n[u*2]=p,n[u*2+1]=x,d=Math.max(d,l*x*Math.exp(-p/c))}return d},H0=(i,e,t,n)=>{if(n.swellAt.fill(.5),n.swellAmp.fill(0),!i||t<=0)return n;let{attack:r,fall:s,max:o,floor:a,gap:l}=qt.screen,c=U0(i,e,d0,a,l,r+s,A0);for(let h=0;h<Math.min(c,o);h+=1){let d=A0[(c-1-h)%o];n.swellAt[h]=z0(d),n.swellAmp[h]=t*i.strengths[d]*Eh(e-i.times[d],r,s)}return n},z0=i=>.15+.7*(i*.618034%1),k0=(i,e,t)=>{if(t.swellAt.fill(.5),t.swellAmp.fill(0),e<=0)return t;let{attack:n,fall:r,max:s}=qt.screen,{period:o,screen:a}=qt.steady,l=o*2,c=0;for(let h=Math.floor((i-o)/l);h>=0&&c<s;h-=1){let d=i-(h*l+o);if(d>=n+r)break;t.swellAt[c]=z0(h),t.swellAmp[c]=e*a*Eh(d,n,r),c+=1}return t};var G0={type:"change"},af={type:"start"},W0={type:"end"},_h=new Fr,V0=new Rn,fT=Math.cos(70*Nd.DEG2RAD),bn=new _,oi=2*Math.PI,Ut={NONE:-1,ROTATE:0,DOLLY:1,PAN:2,TOUCH_ROTATE:3,TOUCH_PAN:4,TOUCH_DOLLY_PAN:5,TOUCH_DOLLY_ROTATE:6},of=1e-6,Th=class extends wa{constructor(e,t=null){super(e,t),this.state=Ut.NONE,this.target=new _,this.cursor=new _,this.minDistance=0,this.maxDistance=1/0,this.minZoom=0,this.maxZoom=1/0,this.minTargetRadius=0,this.maxTargetRadius=1/0,this.minPolarAngle=0,this.maxPolarAngle=Math.PI,this.minAzimuthAngle=-1/0,this.maxAzimuthAngle=1/0,this.enableDamping=!1,this.dampingFactor=.05,this.enableZoom=!0,this.zoomSpeed=1,this.enableRotate=!0,this.rotateSpeed=1,this.keyRotateSpeed=1,this.enablePan=!0,this.panSpeed=1,this.screenSpacePanning=!0,this.keyPanSpeed=7,this.zoomToCursor=!1,this.autoRotate=!1,this.autoRotateSpeed=2,this.keys={LEFT:"ArrowLeft",UP:"ArrowUp",RIGHT:"ArrowRight",BOTTOM:"ArrowDown"},this.mouseButtons={LEFT:Vr.ROTATE,MIDDLE:Vr.DOLLY,RIGHT:Vr.PAN},this.touches={ONE:Wr.ROTATE,TWO:Wr.DOLLY_PAN},this.target0=this.target.clone(),this.position0=this.object.position.clone(),this.zoom0=this.object.zoom,this._cursorStyle="auto",this._domElementKeyEvents=null,this._lastPosition=new _,this._lastQuaternion=new Cn,this._lastTargetPosition=new _,this._quat=new Cn().setFromUnitVectors(e.up,new _(0,1,0)),this._quatInverse=this._quat.clone().invert(),this._spherical=new Gr,this._sphericalDelta=new Gr,this._scale=1,this._panOffset=new _,this._rotateStart=new Y,this._rotateEnd=new Y,this._rotateDelta=new Y,this._panStart=new Y,this._panEnd=new Y,this._panDelta=new Y,this._dollyStart=new Y,this._dollyEnd=new Y,this._dollyDelta=new Y,this._dollyDirection=new _,this._mouse=new Y,this._performCursorZoom=!1,this._pointers=[],this._pointerPositions={},this._controlActive=!1,this._onPointerMove=mT.bind(this),this._onPointerDown=pT.bind(this),this._onPointerUp=gT.bind(this),this._onContextMenu=ET.bind(this),this._onMouseWheel=yT.bind(this),this._onKeyDown=bT.bind(this),this._onTouchStart=MT.bind(this),this._onTouchMove=ST.bind(this),this._onMouseDown=xT.bind(this),this._onMouseMove=vT.bind(this),this._interceptControlDown=_T.bind(this),this._interceptControlUp=TT.bind(this),this.domElement!==null&&this.connect(this.domElement),this.update()}set cursorStyle(e){this._cursorStyle=e,e==="grab"?this.domElement.style.cursor="grab":this.domElement.style.cursor="auto"}get cursorStyle(){return this._cursorStyle}connect(e){super.connect(e),this.domElement.addEventListener("pointerdown",this._onPointerDown),this.domElement.addEventListener("pointercancel",this._onPointerUp),this.domElement.addEventListener("contextmenu",this._onContextMenu),this.domElement.addEventListener("wheel",this._onMouseWheel,{passive:!1}),this.domElement.getRootNode().addEventListener("keydown",this._interceptControlDown,{passive:!0,capture:!0}),this.domElement.style.touchAction="none"}disconnect(){this.domElement.removeEventListener("pointerdown",this._onPointerDown),this.domElement.ownerDocument.removeEventListener("pointermove",this._onPointerMove),this.domElement.ownerDocument.removeEventListener("pointerup",this._onPointerUp),this.domElement.removeEventListener("pointercancel",this._onPointerUp),this.domElement.removeEventListener("wheel",this._onMouseWheel),this.domElement.removeEventListener("contextmenu",this._onContextMenu),this.stopListenToKeyEvents(),this.domElement.getRootNode().removeEventListener("keydown",this._interceptControlDown,{capture:!0}),this.domElement.style.touchAction=""}dispose(){this.disconnect()}getPolarAngle(){return this._spherical.phi}getAzimuthalAngle(){return this._spherical.theta}getDistance(){return this.object.position.distanceTo(this.target)}listenToKeyEvents(e){e.addEventListener("keydown",this._onKeyDown),this._domElementKeyEvents=e}stopListenToKeyEvents(){this._domElementKeyEvents!==null&&(this._domElementKeyEvents.removeEventListener("keydown",this._onKeyDown),this._domElementKeyEvents=null)}saveState(){this.target0.copy(this.target),this.position0.copy(this.object.position),this.zoom0=this.object.zoom}reset(){this.target.copy(this.target0),this.object.position.copy(this.position0),this.object.zoom=this.zoom0,this.object.updateProjectionMatrix(),this.dispatchEvent(G0),this.update(),this.state=Ut.NONE}pan(e,t){this._pan(e,t),this.update()}dollyIn(e){this._dollyIn(e),this.update()}dollyOut(e){this._dollyOut(e),this.update()}rotateLeft(e){this._rotateLeft(e),this.update()}rotateUp(e){this._rotateUp(e),this.update()}update(e=null){let t=this.object.position;bn.copy(t).sub(this.target),bn.applyQuaternion(this._quat),this._spherical.setFromVector3(bn),this.autoRotate&&this.state===Ut.NONE&&this._rotateLeft(this._getAutoRotationAngle(e)),this.enableDamping?(this._spherical.theta+=this._sphericalDelta.theta*this.dampingFactor,this._spherical.phi+=this._sphericalDelta.phi*this.dampingFactor):(this._spherical.theta+=this._sphericalDelta.theta,this._spherical.phi+=this._sphericalDelta.phi);let n=this.minAzimuthAngle,r=this.maxAzimuthAngle;isFinite(n)&&isFinite(r)&&(n<-Math.PI?n+=oi:n>Math.PI&&(n-=oi),r<-Math.PI?r+=oi:r>Math.PI&&(r-=oi),n<=r?this._spherical.theta=Math.max(n,Math.min(r,this._spherical.theta)):this._spherical.theta=this._spherical.theta>(n+r)/2?Math.max(n,this._spherical.theta):Math.min(r,this._spherical.theta)),this._spherical.phi=Math.max(this.minPolarAngle,Math.min(this.maxPolarAngle,this._spherical.phi)),this._spherical.makeSafe(),this.enableDamping===!0?this.target.addScaledVector(this._panOffset,this.dampingFactor):this.target.add(this._panOffset),this.target.sub(this.cursor),this.target.clampLength(this.minTargetRadius,this.maxTargetRadius),this.target.add(this.cursor);let s=!1;if(this.zoomToCursor&&this._performCursorZoom||this.object.isOrthographicCamera)this._spherical.radius=this._clampDistance(this._spherical.radius);else{let o=this._spherical.radius;this._spherical.radius=this._clampDistance(this._spherical.radius*this._scale),s=o!=this._spherical.radius}if(bn.setFromSpherical(this._spherical),bn.applyQuaternion(this._quatInverse),t.copy(this.target).add(bn),this.object.lookAt(this.target),this.enableDamping===!0?(this._sphericalDelta.theta*=1-this.dampingFactor,this._sphericalDelta.phi*=1-this.dampingFactor,this._panOffset.multiplyScalar(1-this.dampingFactor)):(this._sphericalDelta.set(0,0,0),this._panOffset.set(0,0,0)),this.zoomToCursor&&this._performCursorZoom){let o=null;if(this.object.isPerspectiveCamera){let a=bn.length();o=this._clampDistance(a*this._scale);let l=a-o;this.object.position.addScaledVector(this._dollyDirection,l),this.object.updateMatrixWorld(),s=!!l}else if(this.object.isOrthographicCamera){let a=new _(this._mouse.x,this._mouse.y,0);a.unproject(this.object);let l=this.object.zoom;this.object.zoom=Math.max(this.minZoom,Math.min(this.maxZoom,this.object.zoom/this._scale)),this.object.updateProjectionMatrix(),s=l!==this.object.zoom;let c=new _(this._mouse.x,this._mouse.y,0);c.unproject(this.object),this.object.position.sub(c).add(a),this.object.updateMatrixWorld(),o=bn.length()}else console.warn("WARNING: OrbitControls.js encountered an unknown camera type - zoom to cursor disabled."),this.zoomToCursor=!1;o!==null&&(this.screenSpacePanning?this.target.set(0,0,-1).transformDirection(this.object.matrix).multiplyScalar(o).add(this.object.position):(_h.origin.copy(this.object.position),_h.direction.set(0,0,-1).transformDirection(this.object.matrix),Math.abs(this.object.up.dot(_h.direction))<fT?this.object.lookAt(this.target):(V0.setFromNormalAndCoplanarPoint(this.object.up,this.target),_h.intersectPlane(V0,this.target))))}else if(this.object.isOrthographicCamera){let o=this.object.zoom;this.object.zoom=Math.max(this.minZoom,Math.min(this.maxZoom,this.object.zoom/this._scale)),o!==this.object.zoom&&(this.object.updateProjectionMatrix(),s=!0)}return this._scale=1,this._performCursorZoom=!1,s||this._lastPosition.distanceToSquared(this.object.position)>of||8*(1-this._lastQuaternion.dot(this.object.quaternion))>of||this._lastTargetPosition.distanceToSquared(this.target)>of?(this.dispatchEvent(G0),this._lastPosition.copy(this.object.position),this._lastQuaternion.copy(this.object.quaternion),this._lastTargetPosition.copy(this.target),!0):!1}_getAutoRotationAngle(e){return e!==null?oi/60*this.autoRotateSpeed*e:oi/60/60*this.autoRotateSpeed}_getZoomScale(e){let t=Math.abs(e*.01);return Math.pow(.95,this.zoomSpeed*t)}_rotateLeft(e){this._sphericalDelta.theta-=e}_rotateUp(e){this._sphericalDelta.phi-=e}_panLeft(e,t){bn.setFromMatrixColumn(t,0),bn.multiplyScalar(-e),this._panOffset.add(bn)}_panUp(e,t){this.screenSpacePanning===!0?bn.setFromMatrixColumn(t,1):(bn.setFromMatrixColumn(t,0),bn.crossVectors(this.object.up,bn)),bn.multiplyScalar(e),this._panOffset.add(bn)}_pan(e,t){let n=this.domElement;if(this.object.isPerspectiveCamera){let r=this.object.position;bn.copy(r).sub(this.target);let s=bn.length();s*=Math.tan(this.object.fov/2*Math.PI/180),this._panLeft(2*e*s/n.clientHeight,this.object.matrix),this._panUp(2*t*s/n.clientHeight,this.object.matrix)}else this.object.isOrthographicCamera?(this._panLeft(e*(this.object.right-this.object.left)/this.object.zoom/n.clientWidth,this.object.matrix),this._panUp(t*(this.object.top-this.object.bottom)/this.object.zoom/n.clientHeight,this.object.matrix)):(console.warn("WARNING: OrbitControls.js encountered an unknown camera type - pan disabled."),this.enablePan=!1)}_dollyOut(e){this.object.isPerspectiveCamera||this.object.isOrthographicCamera?this._scale/=e:(console.warn("WARNING: OrbitControls.js encountered an unknown camera type - dolly/zoom disabled."),this.enableZoom=!1)}_dollyIn(e){this.object.isPerspectiveCamera||this.object.isOrthographicCamera?this._scale*=e:(console.warn("WARNING: OrbitControls.js encountered an unknown camera type - dolly/zoom disabled."),this.enableZoom=!1)}_updateZoomParameters(e,t){if(!this.zoomToCursor)return;this._performCursorZoom=!0;let n=this.domElement.getBoundingClientRect(),r=e-n.left,s=t-n.top,o=n.width,a=n.height;this._mouse.x=r/o*2-1,this._mouse.y=-(s/a)*2+1,this._dollyDirection.set(this._mouse.x,this._mouse.y,1).unproject(this.object).sub(this.object.position).normalize()}_clampDistance(e){return Math.max(this.minDistance,Math.min(this.maxDistance,e))}_handleMouseDownRotate(e){this._rotateStart.set(e.clientX,e.clientY)}_handleMouseDownDolly(e){this._updateZoomParameters(e.clientX,e.clientX),this._dollyStart.set(e.clientX,e.clientY)}_handleMouseDownPan(e){this._panStart.set(e.clientX,e.clientY)}_handleMouseMoveRotate(e){this._rotateEnd.set(e.clientX,e.clientY),this._rotateDelta.subVectors(this._rotateEnd,this._rotateStart).multiplyScalar(this.rotateSpeed);let t=this.domElement;this._rotateLeft(oi*this._rotateDelta.x/t.clientHeight),this._rotateUp(oi*this._rotateDelta.y/t.clientHeight),this._rotateStart.copy(this._rotateEnd),this.update()}_handleMouseMoveDolly(e){this._dollyEnd.set(e.clientX,e.clientY),this._dollyDelta.subVectors(this._dollyEnd,this._dollyStart),this._dollyDelta.y>0?this._dollyOut(this._getZoomScale(this._dollyDelta.y)):this._dollyDelta.y<0&&this._dollyIn(this._getZoomScale(this._dollyDelta.y)),this._dollyStart.copy(this._dollyEnd),this.update()}_handleMouseMovePan(e){this._panEnd.set(e.clientX,e.clientY),this._panDelta.subVectors(this._panEnd,this._panStart).multiplyScalar(this.panSpeed),this._pan(this._panDelta.x,this._panDelta.y),this._panStart.copy(this._panEnd),this.update()}_handleMouseWheel(e){this._updateZoomParameters(e.clientX,e.clientY),e.deltaY<0?this._dollyIn(this._getZoomScale(e.deltaY)):e.deltaY>0&&this._dollyOut(this._getZoomScale(e.deltaY)),this.update()}_handleKeyDown(e){let t=!1;switch(e.code){case this.keys.UP:e.ctrlKey||e.metaKey||e.shiftKey?this.enableRotate&&this._rotateUp(oi*this.keyRotateSpeed/this.domElement.clientHeight):this.enablePan&&this._pan(0,this.keyPanSpeed),t=!0;break;case this.keys.BOTTOM:e.ctrlKey||e.metaKey||e.shiftKey?this.enableRotate&&this._rotateUp(-oi*this.keyRotateSpeed/this.domElement.clientHeight):this.enablePan&&this._pan(0,-this.keyPanSpeed),t=!0;break;case this.keys.LEFT:e.ctrlKey||e.metaKey||e.shiftKey?this.enableRotate&&this._rotateLeft(oi*this.keyRotateSpeed/this.domElement.clientHeight):this.enablePan&&this._pan(this.keyPanSpeed,0),t=!0;break;case this.keys.RIGHT:e.ctrlKey||e.metaKey||e.shiftKey?this.enableRotate&&this._rotateLeft(-oi*this.keyRotateSpeed/this.domElement.clientHeight):this.enablePan&&this._pan(-this.keyPanSpeed,0),t=!0;break}t&&(e.preventDefault(),this.update())}_handleTouchStartRotate(e){if(this._pointers.length===1)this._rotateStart.set(e.pageX,e.pageY);else{let t=this._getSecondPointerPosition(e),n=.5*(e.pageX+t.x),r=.5*(e.pageY+t.y);this._rotateStart.set(n,r)}}_handleTouchStartPan(e){if(this._pointers.length===1)this._panStart.set(e.pageX,e.pageY);else{let t=this._getSecondPointerPosition(e),n=.5*(e.pageX+t.x),r=.5*(e.pageY+t.y);this._panStart.set(n,r)}}_handleTouchStartDolly(e){let t=this._getSecondPointerPosition(e),n=e.pageX-t.x,r=e.pageY-t.y,s=Math.sqrt(n*n+r*r);this._dollyStart.set(0,s)}_handleTouchStartDollyPan(e){this.enableZoom&&this._handleTouchStartDolly(e),this.enablePan&&this._handleTouchStartPan(e)}_handleTouchStartDollyRotate(e){this.enableZoom&&this._handleTouchStartDolly(e),this.enableRotate&&this._handleTouchStartRotate(e)}_handleTouchMoveRotate(e){if(this._pointers.length==1)this._rotateEnd.set(e.pageX,e.pageY);else{let n=this._getSecondPointerPosition(e),r=.5*(e.pageX+n.x),s=.5*(e.pageY+n.y);this._rotateEnd.set(r,s)}this._rotateDelta.subVectors(this._rotateEnd,this._rotateStart).multiplyScalar(this.rotateSpeed);let t=this.domElement;this._rotateLeft(oi*this._rotateDelta.x/t.clientHeight),this._rotateUp(oi*this._rotateDelta.y/t.clientHeight),this._rotateStart.copy(this._rotateEnd)}_handleTouchMovePan(e){if(this._pointers.length===1)this._panEnd.set(e.pageX,e.pageY);else{let t=this._getSecondPointerPosition(e),n=.5*(e.pageX+t.x),r=.5*(e.pageY+t.y);this._panEnd.set(n,r)}this._panDelta.subVectors(this._panEnd,this._panStart).multiplyScalar(this.panSpeed),this._pan(this._panDelta.x,this._panDelta.y),this._panStart.copy(this._panEnd)}_handleTouchMoveDolly(e){let t=this._getSecondPointerPosition(e),n=e.pageX-t.x,r=e.pageY-t.y,s=Math.sqrt(n*n+r*r);this._dollyEnd.set(0,s),this._dollyDelta.set(0,Math.pow(this._dollyEnd.y/this._dollyStart.y,this.zoomSpeed)),this._dollyOut(this._dollyDelta.y),this._dollyStart.copy(this._dollyEnd);let o=(e.pageX+t.x)*.5,a=(e.pageY+t.y)*.5;this._updateZoomParameters(o,a)}_handleTouchMoveDollyPan(e){this.enableZoom&&this._handleTouchMoveDolly(e),this.enablePan&&this._handleTouchMovePan(e)}_handleTouchMoveDollyRotate(e){this.enableZoom&&this._handleTouchMoveDolly(e),this.enableRotate&&this._handleTouchMoveRotate(e)}_addPointer(e){this._pointers.push(e.pointerId)}_removePointer(e){delete this._pointerPositions[e.pointerId];for(let t=0;t<this._pointers.length;t++)if(this._pointers[t]==e.pointerId){this._pointers.splice(t,1);return}}_isTrackingPointer(e){for(let t=0;t<this._pointers.length;t++)if(this._pointers[t]==e.pointerId)return!0;return!1}_trackPointer(e){let t=this._pointerPositions[e.pointerId];t===void 0&&(t=new Y,this._pointerPositions[e.pointerId]=t),t.set(e.pageX,e.pageY)}_getSecondPointerPosition(e){let t=e.pointerId===this._pointers[0]?this._pointers[1]:this._pointers[0];return this._pointerPositions[t]}_customWheelEvent(e){let t=e.deltaMode,n={clientX:e.clientX,clientY:e.clientY,deltaY:e.deltaY};switch(t){case 1:n.deltaY*=16;break;case 2:n.deltaY*=100;break}return e.ctrlKey&&!this._controlActive&&(n.deltaY*=10),n}};function pT(i){this.enabled!==!1&&(this._pointers.length===0&&(this.domElement.setPointerCapture(i.pointerId),this.domElement.ownerDocument.addEventListener("pointermove",this._onPointerMove),this.domElement.ownerDocument.addEventListener("pointerup",this._onPointerUp)),!this._isTrackingPointer(i)&&(this._addPointer(i),i.pointerType==="touch"?this._onTouchStart(i):this._onMouseDown(i),this._cursorStyle==="grab"&&(this.domElement.style.cursor="grabbing")))}function mT(i){this.enabled!==!1&&(i.pointerType==="touch"?this._onTouchMove(i):this._onMouseMove(i))}function gT(i){switch(this._removePointer(i),this._pointers.length){case 0:this.domElement.releasePointerCapture(i.pointerId),this.domElement.ownerDocument.removeEventListener("pointermove",this._onPointerMove),this.domElement.ownerDocument.removeEventListener("pointerup",this._onPointerUp),this.dispatchEvent(W0),this.state=Ut.NONE,this._cursorStyle==="grab"&&(this.domElement.style.cursor="grab");break;case 1:let e=this._pointers[0],t=this._pointerPositions[e];this._onTouchStart({pointerId:e,pageX:t.x,pageY:t.y});break}}function xT(i){let e;switch(i.button){case 0:e=this.mouseButtons.LEFT;break;case 1:e=this.mouseButtons.MIDDLE;break;case 2:e=this.mouseButtons.RIGHT;break;default:e=-1}switch(e){case Vr.DOLLY:if(this.enableZoom===!1)return;this._handleMouseDownDolly(i),this.state=Ut.DOLLY;break;case Vr.ROTATE:if(i.ctrlKey||i.metaKey||i.shiftKey){if(this.enablePan===!1)return;this._handleMouseDownPan(i),this.state=Ut.PAN}else{if(this.enableRotate===!1)return;this._handleMouseDownRotate(i),this.state=Ut.ROTATE}break;case Vr.PAN:if(i.ctrlKey||i.metaKey||i.shiftKey){if(this.enableRotate===!1)return;this._handleMouseDownRotate(i),this.state=Ut.ROTATE}else{if(this.enablePan===!1)return;this._handleMouseDownPan(i),this.state=Ut.PAN}break;default:this.state=Ut.NONE}this.state!==Ut.NONE&&this.dispatchEvent(af)}function vT(i){switch(this.state){case Ut.ROTATE:if(this.enableRotate===!1)return;this._handleMouseMoveRotate(i);break;case Ut.DOLLY:if(this.enableZoom===!1)return;this._handleMouseMoveDolly(i);break;case Ut.PAN:if(this.enablePan===!1)return;this._handleMouseMovePan(i);break}}function yT(i){this.enabled===!1||this.enableZoom===!1||this.state!==Ut.NONE||(i.preventDefault(),this.dispatchEvent(af),this._handleMouseWheel(this._customWheelEvent(i)),this.dispatchEvent(W0))}function bT(i){this.enabled!==!1&&this._handleKeyDown(i)}function MT(i){switch(this._trackPointer(i),this._pointers.length){case 1:switch(this.touches.ONE){case Wr.ROTATE:if(this.enableRotate===!1)return;this._handleTouchStartRotate(i),this.state=Ut.TOUCH_ROTATE;break;case Wr.PAN:if(this.enablePan===!1)return;this._handleTouchStartPan(i),this.state=Ut.TOUCH_PAN;break;default:this.state=Ut.NONE}break;case 2:switch(this.touches.TWO){case Wr.DOLLY_PAN:if(this.enableZoom===!1&&this.enablePan===!1)return;this._handleTouchStartDollyPan(i),this.state=Ut.TOUCH_DOLLY_PAN;break;case Wr.DOLLY_ROTATE:if(this.enableZoom===!1&&this.enableRotate===!1)return;this._handleTouchStartDollyRotate(i),this.state=Ut.TOUCH_DOLLY_ROTATE;break;default:this.state=Ut.NONE}break;default:this.state=Ut.NONE}this.state!==Ut.NONE&&this.dispatchEvent(af)}function ST(i){switch(this._trackPointer(i),this.state){case Ut.TOUCH_ROTATE:if(this.enableRotate===!1)return;this._handleTouchMoveRotate(i),this.update();break;case Ut.TOUCH_PAN:if(this.enablePan===!1)return;this._handleTouchMovePan(i),this.update();break;case Ut.TOUCH_DOLLY_PAN:if(this.enableZoom===!1&&this.enablePan===!1)return;this._handleTouchMoveDollyPan(i),this.update();break;case Ut.TOUCH_DOLLY_ROTATE:if(this.enableZoom===!1&&this.enableRotate===!1)return;this._handleTouchMoveDollyRotate(i),this.update();break;default:this.state=Ut.NONE}}function ET(i){this.enabled!==!1&&i.preventDefault()}function _T(i){i.key==="Control"&&(this._controlActive=!0,this.domElement.getRootNode().addEventListener("keyup",this._interceptControlUp,{passive:!0,capture:!0}))}function TT(i){i.key==="Control"&&(this._controlActive=!1,this.domElement.getRootNode().removeEventListener("keyup",this._interceptControlUp,{passive:!0,capture:!0}))}var Wi=Math.PI/180,mn={azimuthRange:75*Wi,minElevation:20*Wi,maxElevation:70*Wi,minZoom:.75,maxZoom:3.6,pan:5,idleReturnSeconds:8},wT=4,AT=i=>{let e=(t,n)=>Math.sin(i/t*Math.PI*2+n);return{azimuth:15*e(67,0)+5*e(29,1.3),elevation:4*e(47,.7),zoom:Math.exp(.08*e(41,2.1)),panX:.45*e(53,.4),panZ:.3*e(71,2.6)}},RT=.02,Y0=.05,CT=60,PT=.85,K0=(i,e)=>new _(Math.sin(i)*Math.cos(e),Math.sin(e),Math.cos(i)*Math.cos(e)),ir=(i,e,t)=>Math.min(t,Math.max(e,i)),LT=(i,e)=>i===e||!!i&&!!e&&Math.abs(i.azimuth-e.azimuth)<1e-4&&Math.abs(i.elevation-e.elevation)<1e-4&&Math.abs(i.zoom-e.zoom)<1e-5&&Math.abs(i.panX-e.panX)<1e-4&&Math.abs(i.panZ-e.panZ)<1e-4,wh=class{camera;controls=null;base=new _;target=new _;framing={points:[new _],view:{azimuth:45*Wi,elevation:31*Wi,zoom:1}};fitCenter=new _;fitUp=new _;halfHeight=8;fitHalf={width:9,height:7};aspect=16/9;custom=null;interacting=!1;idleSince=0;returning=!1;commitPending=!1;spherical=new Gr;motion=!1;motionSpeed=1;motionTime=0;motionWeight=0;needsRender=!0;gyro=!1;gyroOffsets={azimuth:0,elevation:0};gyroApplied={azimuth:0,elevation:0};gyroTargets={azimuth:0,elevation:0};onCommit=null;onWake=null;constructor(){this.camera=new si(-8,8,4.5,-4.5,.1,200),this.camera.name="Camera"}get defaultView(){return this.framing.view}setFraming(e,t){this.framing=e,this.custom=t,this.interacting=!1,this.returning=!1,this.commitPending=!1,this.idleSince=0,this.fitDefault(),this.applyLimits(),this.settle()}setMotion(e,t=1){this.motionSpeed=t,e!==this.motion&&(this.motion=e,this.needsRender=!0)}setGyro(e){e!==this.gyro&&(this.gyro=e,e||(this.gyroTargets.azimuth=0,this.gyroTargets.elevation=0),this.needsRender=!0,this.onWake?.())}setGyroOffsets(e){this.gyro&&(e.azimuth===this.gyroTargets.azimuth&&e.elevation===this.gyroTargets.elevation||(this.gyroTargets.azimuth=e.azimuth,this.gyroTargets.elevation=e.elevation,this.onWake?.()))}get gyroMoving(){return Math.abs(this.gyroTargets.azimuth-this.gyroOffsets.azimuth)>1e-4||Math.abs(this.gyroTargets.elevation-this.gyroOffsets.elevation)>1e-4}stepGyro(e){if(!this.gyroMoving)return;let t=Math.min(1,e*8),n=(r,s)=>{let o=r+(s-r)*t;return Math.abs(o-r)>.35?r+Math.sign(o-r)*.35:o};if(this.gyroOffsets.azimuth=n(this.gyroOffsets.azimuth,this.gyroTargets.azimuth),this.gyroOffsets.elevation=n(this.gyroOffsets.elevation,this.gyroTargets.elevation),this.needsRender=!0,this.still){this.settle();return}if(!this.interacting&&!this.returning&&!this.commitPending){let r=this.view();this.place({azimuth:r.azimuth-this.gyroApplied.azimuth,elevation:r.elevation-this.gyroApplied.elevation,zoom:r.zoom},this.target.clone())}}setCustom(e){if(LT(e,this.custom))return;let t=e!==null&&this.custom===null&&this.controls!==null&&(this.idleSince>0||this.returning);if(this.custom=e,this.returning=!1,this.idleSince=0,this.commitPending=!1,t){this.custom=this.offset(),this.onCommit?.(this.custom);return}if(!this.interacting){if(e===null&&this.controls){this.returning=!0,this.needsRender=!0;return}this.settle()}}fitDefault(){let{view:e}=this.framing,n=K0(e.azimuth,e.elevation).clone().negate(),r=new _().crossVectors(n,new _(0,1,0)).normalize(),s=new _().crossVectors(r,n).normalize(),o=1/0,a=-1/0,l=1/0,c=-1/0;this.framing.points.forEach(u=>{let f=u.dot(r),p=u.dot(s);o=Math.min(o,f),a=Math.max(a,f),l=Math.min(l,p),c=Math.max(c,p)});let h=(o+a)/2,d=(l+c)/2;this.fitUp.copy(s),this.fitCenter.copy(r.multiplyScalar(h)).add(s.clone().multiplyScalar(d)),this.fitHalf={width:(a-o)/2,height:(c-l)/2},this.applyFrustum()}applyFrustum(){let e=1-RT*2-Y0,t=Math.max(this.fitHalf.height,this.fitHalf.width/this.aspect)/e;this.halfHeight=t;let n=Math.max(0,this.fitHalf.height/e-t/this.framing.view.zoom),r=this.view(),s=this.target.clone().sub(this.base);this.base.copy(this.fitCenter).addScaledVector(this.fitUp,n*(PT-.5)*2),this.place(r,this.base.clone().add(s));let o=t*Y0;this.camera.left=-t*this.aspect,this.camera.right=t*this.aspect,this.camera.top=t-o,this.camera.bottom=-t-o,this.camera.updateProjectionMatrix(),this.needsRender=!0}setAspect(e,t){let n=e/Math.max(1,t);Math.abs(n-this.aspect)<1e-4||(this.aspect=n,this.applyFrustum())}axes(){let e=this.framing.view.azimuth;return{right:new _(Math.cos(e),0,-Math.sin(e)),back:new _(-Math.sin(e),0,-Math.cos(e))}}restView(){let e=this.framing.view,t=this.custom;return t?{azimuth:e.azimuth+t.azimuth*Wi,elevation:ir(e.elevation+t.elevation*Wi,mn.minElevation,mn.maxElevation),zoom:ir(e.zoom*t.zoom,mn.minZoom,mn.maxZoom)}:e}restTarget(e=0,t=0){let n=this.custom;if(!n&&e===0&&t===0)return this.base.clone();let{right:r,back:s}=this.axes(),o=mn.pan,a=ir((n?.panX??0)+e,-o,o),l=ir((n?.panZ??0)+t,-o,o);return this.base.clone().addScaledVector(r,a).addScaledVector(s,l)}settle(){let e=this.restView(),t=this.motionWeight*this.motionWeight*(3-2*this.motionWeight);if(t<=0){this.place(e,this.restTarget());return}let n=AT(this.motionTime),r=this.framing.view.azimuth,s=mn.azimuthRange,o=t*Math.min(1,this.framing.view.zoom/e.zoom);this.place({azimuth:ir(e.azimuth+n.azimuth*Wi*t,r-s,r+s),elevation:ir(e.elevation+n.elevation*Wi*t,mn.minElevation,mn.maxElevation),zoom:ir(e.zoom*n.zoom**t,mn.minZoom,mn.maxZoom)},this.restTarget(n.panX*o,n.panZ*o))}offset(){let e=this.framing.view,t=this.view(),n=this.target.clone().sub(this.base),{right:r,back:s}=this.axes();return{azimuth:(t.azimuth-e.azimuth)/Wi,elevation:(t.elevation-e.elevation)/Wi,zoom:t.zoom/e.zoom,panX:n.dot(r),panZ:n.dot(s)}}place(e,t){this.target.copy(t),this.controls?.target.copy(t);let n=e.azimuth+this.gyroOffsets.azimuth,r=ir(e.elevation+this.gyroOffsets.elevation,mn.minElevation,mn.maxElevation);this.gyroApplied.azimuth=this.gyroOffsets.azimuth,this.gyroApplied.elevation=this.gyroOffsets.elevation,this.camera.position.copy(t).addScaledVector(K0(n,r),CT),this.camera.zoom=e.zoom,this.camera.lookAt(t),this.camera.updateProjectionMatrix(),this.controls?.update(),this.needsRender=!0}placeAt(e){this.place(e,this.target)}placeAtRest(){this.settle()}view(){return this.spherical.setFromVector3(this.camera.position.clone().sub(this.target)),{azimuth:this.spherical.theta,elevation:Math.PI/2-this.spherical.phi,zoom:this.camera.zoom}}attach(e){if(this.controls)return;let t=new Th(this.camera,e);e.setAttribute("data-takes-drag",""),t.target.copy(this.target),t.enablePan=!0,t.screenSpacePanning=!1,t.panSpeed=.8,t.enableDamping=!0,t.dampingFactor=.08,t.rotateSpeed=.55,t.zoomSpeed=.8,t.minPolarAngle=Math.PI/2-mn.maxElevation,t.maxPolarAngle=Math.PI/2-mn.minElevation,t.minZoom=mn.minZoom,t.maxZoom=mn.maxZoom,t.addEventListener("start",this.onStart),t.addEventListener("end",this.onEnd),t.addEventListener("change",this.onChange),this.controls=t,this.applyLimits(),t.update()}applyLimits(){this.controls&&(this.controls.minAzimuthAngle=this.framing.view.azimuth-mn.azimuthRange,this.controls.maxAzimuthAngle=this.framing.view.azimuth+mn.azimuthRange)}onStart=()=>{this.interacting=!0,this.motionWeight=0,this.returning=!1,this.commitPending=!1,this.onWake?.()};onEnd=()=>{this.interacting=!1,this.custom?this.commitPending=!0:this.idleSince=performance.now()};onChange=()=>{this.target.copy(this.controls.target),this.needsRender=!0,this.onWake?.()};clampPan(){let e=this.controls,t=e.target.clone().sub(this.base),{right:n,back:r}=this.axes(),s=mn.pan,o=t.dot(n),a=t.dot(r);if(Math.abs(o)<=s&&Math.abs(a)<=s&&Math.abs(t.y)<1e-6)return;let l=this.base.clone().addScaledVector(n,ir(o,-s,s)).addScaledVector(r,ir(a,-s,s));this.camera.position.add(l.clone().sub(e.target)),e.target.copy(l),this.target.copy(l)}get still(){return!this.interacting&&!this.returning&&!this.commitPending&&this.idleSince===0}get ramping(){return this.motion?this.still&&this.motionWeight<1:this.motionWeight>0}get busy(){return this.interacting||this.returning||this.commitPending||this.needsRender||this.ramping||this.gyroMoving}update(e,t){let n=this.controls;if(this.stepGyro(e),!n){this.stepMotion(e,t);return}let r=this.framing.view;if(!this.custom&&!this.interacting&&!this.returning&&this.idleSince>0&&performance.now()-this.idleSince>mn.idleReturnSeconds*1e3){let o=this.view(),a=Math.abs(o.azimuth-r.azimuth)+Math.abs(o.elevation-r.elevation)+Math.abs(o.zoom-r.zoom)+this.target.distanceTo(this.base);this.returning=a>.001,this.idleSince=0}if(this.returning){let o=this.view(),a=this.restView(),l=1-Math.exp(-e*1.6),c={azimuth:o.azimuth+(a.azimuth-o.azimuth)*l,elevation:o.elevation+(a.elevation-o.elevation)*l,zoom:o.zoom+(a.zoom-o.zoom)*l},h=this.restTarget(),d=this.target.clone().lerp(h,l),u=Math.abs(c.azimuth-a.azimuth)<2e-4&&Math.abs(c.elevation-a.elevation)<2e-4&&Math.abs(c.zoom-a.zoom)<2e-4&&d.distanceTo(h)<.002;this.place(u?a:c,u?h:d),u&&(this.returning=!1)}this.stepMotion(e,t),this.clampPan();let s=n.update();s&&this.target.copy(n.target),this.commitPending&&!this.interacting&&!s&&(this.commitPending=!1,this.custom=this.offset(),this.onCommit?.(this.custom))}stepMotion(e,t){if(!this.still){this.motionWeight=0;return}this.motion&&(this.motionTime+=t*this.motionSpeed);let n=this.motionWeight,r=e/wT;this.motionWeight=this.motion?Math.min(1,n+r):Math.max(0,n-r),(n>0||this.motionWeight>0)&&(this.motionWeight!==n||this.motion&&t>0)&&this.settle()}rendered(){this.needsRender=!1}get focusDistance(){return this.camera.position.distanceTo(this.target)}depthOf(e){let t=this.target.clone().sub(this.camera.position).normalize();return e.clone().sub(this.camera.position).dot(t)}get frustumHalfHeight(){return this.halfHeight/this.camera.zoom}dispose(){this.controls&&(this.controls.removeEventListener("start",this.onStart),this.controls.removeEventListener("end",this.onEnd),this.controls.removeEventListener("change",this.onChange),this.controls.domElement?.removeAttribute("data-takes-drag"),this.controls.dispose(),this.controls=null)}};var q0=i=>!1,Z0={getState:()=>({tiltEnabled:!1})};var j0=i=>()=>{};var Ah=class{elapsed=0;delta=0;realDelta=0;paused=!1;timeScale=1;last=-1;tick(e){let t=this.last<0?0:Math.min(.1,Math.max(0,(e-this.last)/1e3));this.last=e,this.realDelta=t,this.delta=this.paused?0:t*this.timeScale,this.elapsed+=this.delta}resync(){this.last=-1}};var Rh=i=>i.fullText==="......";var IT=i=>i.words?.[i.words.length-1]?.endTime??i.endTime,DT=(i,e,t)=>e==="none"?{enterDuration:0,exitDuration:0,linePassHold:0}:e==="fast"?{enterDuration:J0(i*.45,.045,.06),exitDuration:J0(i*.22,.03,.04),linePassHold:t==="instant"?0:.03}:{enterDuration:Math.min(.42,Math.max(.22,Math.max(i,.12)*.34)),exitDuration:Math.min(.32,Math.max(.18,Math.max(i,.12)*.18)),linePassHold:t==="instant"?0:.06},BT=i=>i<.1?"micro":i<.18?"short":"normal",FT=i=>i==="micro"?"none":i==="short"?"fast":"normal",NT=i=>i==="micro"?"instant":i==="short"?"fast":"normal",J0=(i,e,t)=>Math.min(Math.max(i,e),t),OT=(i,e,t,n)=>{if(t==="none")return Math.max(i.endTime,i.startTime+.067);let r=DT(e,t,n),s=Math.max(IT(i),i.startTime)+r.linePassHold,o=t==="fast"?Math.max(i.startTime+r.enterDuration+.01,s,i.endTime-r.exitDuration):Math.max(s,i.endTime-r.exitDuration);return Math.max(i.endTime,o+r.exitDuration)};function UT(i,e){let t=typeof i=="number"?{startTime:i,endTime:e??i}:i,n=Math.max(t.endTime-t.startTime,0),r=BT(n),s=FT(r),o=NT(r);return{rawDuration:n,timingClass:r,renderEndTime:OT(t,n,s,o),lineTransitionMode:s,wordRevealMode:o}}var HT=i=>i?i.renderHints??UT(i):null,Ts=i=>i?HT(i)?.renderEndTime??i.endTime:Number.NEGATIVE_INFINITY;var yi=i=>{let e=2166136261;for(let t=0;t<i.length;t+=1)e^=i.charCodeAt(t),e=Math.imul(e,16777619);return e>>>0},zT=(i,e)=>Math.imul((Math.trunc(i)^e)>>>0,2654435761)>>>0,bi=(i,e,t)=>zT(i+Math.imul(e+1,97),t)/4294967296,Gn=i=>{let e=typeof i=="number"?i>>>0:yi(i);return()=>{e=e+1831565813|0;let t=Math.imul(e^e>>>15,1|e);return t=t+Math.imul(t^t>>>7,61|t)^t,((t^t>>>14)>>>0)/4294967296}};var kT=2.6,Q0=.12,$0=(i,e)=>{let t=-1;for(let o=0;o<i.length&&i[o].startTime<=e+Q0;o+=1)t=o;if(t<0)return{kind:"card"};let n=i[t];if(Rh(n)||!n.fullText.trim())return{kind:"card"};let r=i[t+1],s=Ts(n)+kT;return e>s&&(!r||r.startTime-Q0>e)?{kind:"card"}:{kind:"line",index:t}},eg=(i,e)=>!!i&&i.kind===e.kind&&(i.kind==="card"||e.kind==="line"&&i.index===e.index),lf=i=>!!i&&(i.isChorus===!0||/chorus|副歌/i.test(i.songPart??"")),tg=(i,e)=>e.kind!=="line"?0:lf(i[e.index])?1:0,Pi=(i,e,t=1)=>{let n=6.5/Math.max(.3,t),r=Math.floor(i/n),s=yi(`flicker:${e}`);if(bi(s,r,81)>.42)return 1;let o=bi(s,r,122)*(n-.6),a=i-r*n-o;if(a<0||a>.46)return 1;let l=[[0,.07,.5],[.15,.2,.68],[.32,.36,.8]];for(let[c,h,d]of l)if(a>=c&&a<=h)return d;return 1},Ch=class{value=0;byteScale=!1;step(e,t,n=.06,r=.25){e>1.0001&&(this.byteScale=!0);let s=Math.max(0,Math.min(1,this.byteScale?e/255:e)),o=s>this.value?n:r,a=t<=0?0:1-Math.exp(-t/o);return this.value+=(s-this.value)*a,this.value}},cf=i=>i.filter((e,t)=>lf(e)&&!lf(i[t-1])).map(e=>e.startTime),ng=(i,e)=>{let t=1/0;for(let r=i.length-1;r>=0;r-=1)if(i[r]<=e){t=e-i[r];break}if(t>1.2)return 0;let n=(r,s,o)=>o*Math.exp(-((t-r)**2)/(s*s));return Math.min(1,n(.04,.05,1)+n(.24,.06,.7)+.25*Math.exp(-t*3.5))},Ph=(i,e,t,n)=>{let r=t.title||n;if(i.kind==="card")return`\u266A ${r}${t.artist?` \u2014 ${t.artist}`:""}   \u25C6   OPEN 24H   \u25C6`;let s=e.slice(i.index+1).find(l=>l.fullText.trim()),o=e[i.index],a=[s?`NEXT \u25B8 ${s.fullText}`:"",o?.translation?`\u25C6 ${o.translation}`:""].filter(Boolean);return a.length?`${a.join("   ")}   `:`\u266A ${r}   \u25C6   `};var Xi={night:0,dusk:.45,day:1},So=(i,e,t)=>{let n=Math.min(1,Math.max(0,(t-i)/(e-i)));return n*n*(3-2*n)},GT=i=>{let e=(i%24+24)%24;return e>=5&&e<6.5?So(5,6.5,e):e>=6.5&&e<16.5?1:e>=16.5&&e<17.5?1-(1-Xi.dusk)*So(16.5,17.5,e):e>=17.5&&e<18.5?Xi.dusk*(1-So(17.5,18.5,e)):0},hf=(i,e)=>i==="auto"?GT(e.getHours()+e.getMinutes()/60+e.getSeconds()/3600):Xi[i],VT=[["rain",.35],["clear",.3],["fog",.2],["snow",.15]],uf=(i,e)=>{if(i!=="auto")return i;let t=bi(yi(`machi-weather:${e}`),0,61);for(let[n,r]of VT){if(t<r)return n;t-=r}return"rain"},ig=(i,e)=>({daylight:i,rain:e==="rain"?1:0,snow:e==="snow"?1:0,fog:e==="fog"?1:0}),df=i=>({...i,wetness:i.rain>.5?1:i.fog>.5?.35:0,snowCover:i.snow>.5?1:0}),Zr={daylight:1.6,precipitation:1.4,fog:2.2,wetUp:3,wetDown:20,snowUp:8,snowDown:12},Mo=(i,e,t,n)=>{let r=i+(e-i)*(1-Math.exp(-n/t));return Math.abs(r-e)<.001?e:r},rg=(i,e,t)=>{if(t<=0)return i;let n=Mo(i.rain,e.rain,Zr.precipitation,t),r=Mo(i.snow,e.snow,Zr.precipitation,t),s=Mo(i.fog,e.fog,Zr.fog,t),o=Math.max(n,s*.35),a=Mo(i.wetness,o,o>i.wetness?Zr.wetUp:Zr.wetDown,t),l=Mo(i.snowCover,r,r>i.snowCover?Zr.snowUp:Zr.snowDown,t);return{daylight:Mo(i.daylight,e.daylight,Zr.daylight,t),rain:n,snow:r,fog:s,wetness:a,snowCover:l}},sg=(i,e)=>i.daylight===e.daylight&&i.rain===e.rain&&i.snow===e.snow&&i.fog===e.fog&&i.wetness===e.wetness&&i.snowCover===e.snowCover,Lh=i=>{let{daylight:e}=i,t=Math.max(0,1-Math.abs(e-Xi.dusk)/.38),n=Math.min(1,Math.max(i.rain,i.fog,i.snow*.8)),r=1-e;return{warmth:t,overcast:n,artificial:.55+.45*So(.85,.2,e),streetLamps:So(.62,.3,e),sunIntensity:(1.35+(3-1.35)*e)*(1-.55*n*e)*(1-.25*i.fog),hemiIntensity:2.1+.35*e+.25*n*e,bloom:.12+.38*r,streaks:.55*r*r,clouds:.18+.82*n,stars:r*(1-n)*So(.35,.05,e),mist:.16*(1-.4*e)+.1*i.rain+.45*i.fog+.06*i.snow,haze:.42*i.fog+.08*i.snow}};var Jn={matte:[0,.16],paint:[.3,.65],glass:[.45,.8],chrome:[.5,.85],metal:[.16,.42],ground:[.03,.85]},WT=/^(car|taxiBody|truckCab|truckBox|vendingBody|pumpBody|fridgeBody|jukebox|bike|scooter|stool)/,XT=/(glass|Glass|windowDark)/,YT=/^(chrome|mirrorPole)/,KT=/^(metal|darkMetal|pole|motelPole|antenna|tank|canopyColumn|acUnit|ac$|pipe|wire|signBox|screenFrame|cage|drain)/,qT=/^(asphalt|roadPaint|curb|roofTar|roof$|canopyTop|slab)/,ag=i=>WT.test(i)?Jn.paint:XT.test(i)?Jn.glass:YT.test(i)?Jn.chrome:KT.test(i)?Jn.metal:qT.test(i)?Jn.ground:Jn.matte,ZT=`
uniform vec2 uMachiGloss;
uniform float uMachiWet;
// \u70B9\u5149\u3001\u805A\u5149\u5728\u524D\uFF0C\u5E73\u884C\u5149\u5728\u540E\uFF1A\u8FDB\u5E73\u884C\u5149\u90A3\u6BB5\u4E4B\u524D\u6539\u6210 0\uFF08\u89C1\u4E0B\u9762\u5BF9 lights_fragment_begin \u7684\u6539\u52A8\uFF09\u3002
float machiLocalLight = 1.0;
void RE_Direct_Machi( const in IncidentLight directLight, const in vec3 geometryPosition, const in vec3 geometryNormal, const in vec3 geometryViewDir, const in vec3 geometryClearcoatNormal, const in ToonMaterial material, inout ReflectedLight reflectedLight ) {
    RE_Direct_Toon( directLight, geometryPosition, geometryNormal, geometryViewDir, geometryClearcoatNormal, material, reflectedLight );
    float wet = uMachiWet * (1.0 - machiSheltered(vMachiWorld));
    float gloss = mix(uMachiGloss.x, uMachiGloss.y, wet);
    if (gloss > 0.001) {
        vec3 halfDir = normalize(directLight.direction + geometryViewDir);
        float nh = saturate(dot(geometryNormal, halfDir));
        // \u8D8A\u6E7F\u8D8A\u4EAE\u3001\u8D8A\u96C6\u4E2D\u3002\u706F\u79BB\u5F97\u5F88\u8FD1\u65F6\u5149\u5F88\u5F3A\uFF0C\u9AD8\u5149\u6309\u4EAE\u5EA6\u538B\u4E00\u538B\uFF0C\u4E0D\u81F3\u4E8E\u4E00\u7247\u6B7B\u767D\u3002
        float soft = pow(nh, mix(14.0, 40.0, wet)) * 0.4;
        float core = smoothstep(mix(0.955, 0.975, wet), mix(0.968, 0.985, wet), nh) * machiLocalLight;
        vec3 color = directLight.color / (1.0 + dot(directLight.color, vec3(0.3333)) * 0.8);
        reflectedLight.directDiffuse += color * gloss * (soft * mix(0.5, 1.0, machiLocalLight) + core);
    }
}
#undef RE_Direct
#define RE_Direct RE_Direct_Machi
`,og="#if ( NUM_DIR_LIGHTS > 0 ) && defined( RE_Direct )",Ih=(i,e,t)=>{i.uniforms.uMachiWet=e.uMachiWet,i.uniforms.uMachiGloss={value:new Y(t[0],t[1])},i.fragmentShader=i.fragmentShader.replace("#include <lights_toon_pars_fragment>",`#include <lights_toon_pars_fragment>
${ZT}`).replace("#include <lights_fragment_begin>",ft.lights_fragment_begin.replace(og,`machiLocalLight = 0.0;
${og}`))};var Eo=4,lg=()=>({uMachiSnow:{value:0},uMachiSnowColor:{value:new re(15922682)},uMachiViewUp:{value:new _(0,1,0)},uMachiRoofs:{value:Array.from({length:Eo},()=>new qe)},uMachiRoofY:{value:Array.from({length:Eo},()=>-100)},uMachiWet:{value:0}}),cg=(i,e)=>{for(let t=0;t<Eo;t+=1){let n=e[t];i.uMachiRoofs.value[t].set(n?.x0??0,n?.z0??0,n?.x1??0,n?.z1??0),i.uMachiRoofY.value[t]=n?.y??-100}},jT=`
varying vec3 vMachiWorld;
`,JT=`
{
    vec4 machiLocal = vec4(transformed, 1.0);
    #ifdef USE_INSTANCING
        machiLocal = instanceMatrix * machiLocal;
    #endif
    vMachiWorld = (modelMatrix * machiLocal).xyz;
}
`,QT=`
uniform float uMachiSnow;
uniform vec3 uMachiSnowColor;
uniform vec3 uMachiViewUp;
uniform vec4 uMachiRoofs[${Eo}];
uniform float uMachiRoofY[${Eo}];
varying vec3 vMachiWorld;
float machiSnowHash(vec2 p) { return fract(sin(dot(p, vec2(41.7, 289.3))) * 43758.5453); }
float machiSnowNoise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    vec2 u = f * f * (3.0 - 2.0 * f);
    return mix(mix(machiSnowHash(i), machiSnowHash(i + vec2(1.0, 0.0)), u.x), mix(machiSnowHash(i + vec2(0.0, 1.0)), machiSnowHash(i + vec2(1.0, 1.0)), u.x), u.y);
}
float machiSheltered(vec3 p) {
    for (int i = 0; i < ${Eo}; i++) {
        vec4 r = uMachiRoofs[i];
        if (p.x > r.x && p.x < r.z && p.z > r.y && p.z < r.w && p.y < uMachiRoofY[i] - 0.05) return 1.0;
    }
    return 0.0;
}
`,$T=`
if (uMachiSnow > 0.001) {
    float machiUp = dot(normalize(normal), uMachiViewUp);
    float machiNoise = machiSnowNoise(vMachiWorld.xz * 2.6) * 0.65 + machiSnowNoise(vMachiWorld.xz * 7.1) * 0.35;
    // \u79EF\u5F97\u8D8A\u591A\uFF0C\u566A\u58F0\u7684\u95E8\u69DB\u8D8A\u4F4E\uFF1A\u5148\u662F\u4E00\u5757\u5757\u7684\uFF0C\u540E\u6765\u8FDE\u6210\u4E00\u7247\u3002
    float machiCover = smoothstep(0.5, 0.85, machiUp) * smoothstep(1.0 - uMachiSnow * 0.9, 1.16 - uMachiSnow * 0.9, machiNoise + 0.25);
    machiCover *= 1.0 - machiSheltered(vMachiWorld);
    diffuseColor.rgb = mix(diffuseColor.rgb, uMachiSnowColor, machiCover * min(1.0, uMachiSnow * 1.4));
}
`,Dh=(i,e)=>{Object.assign(i.uniforms,e),i.vertexShader=i.vertexShader.replace("#include <common>",`#include <common>
${jT}`).replace("#include <project_vertex>",`#include <project_vertex>
${JT}`),i.fragmentShader=i.fragmentShader.replace("#include <common>",`#include <common>
${QT}`).replace("#include <normal_fragment_maps>",`#include <normal_fragment_maps>
${$T}`)};var e1=`
uniform float uTime;
uniform sampler2D uReflection;
uniform mat4 uReflectMatrix;
uniform vec2 uPuddleOffset;
uniform float uPuddleAmount;
uniform float uRain;
uniform float uWet;
uniform vec3 uSky;
uniform float uReflectStrength;
uniform float uPuddleBias;
uniform vec2 uKickCenter;
uniform vec4 uKickAge;
uniform vec4 uKickAmp;
varying vec3 vKWorld;

float kHash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float kNoise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    vec2 u = f * f * (3.0 - 2.0 * f);
    return mix(mix(kHash(i), kHash(i + vec2(1.0, 0.0)), u.x), mix(kHash(i + vec2(0.0, 1.0)), kHash(i + vec2(1.0, 1.0)), u.x), u.y);
}
float kPuddle(vec2 p) {
    float n = kNoise(p * 0.62 + uPuddleOffset) * 0.62 + kNoise(p * 1.7 - uPuddleOffset * 1.3) * 0.38;
    float threshold = mix(0.78, 0.46, uPuddleAmount) + uPuddleBias;
    return smoothstep(threshold, threshold + 0.05, n);
}
// \u4E00\u5C42\u6D9F\u6F2A\uFF1A\u6BCF\u683C\u4E00\u4E2A\u968F\u673A\u4E2D\u5FC3\u7684\u6269\u6563\u5706\u73AF\uFF0C\u8FD4\u56DE xz \u65B9\u5411\u7684\u6CD5\u7EBF\u6270\u52A8\u4E0E\u73AF\u7684\u4EAE\u5EA6\u3002
vec3 kRippleLayer(vec2 p, float scale, float t, float salt) {
    vec2 q = p * scale;
    vec2 cell = floor(q);
    vec2 center = cell + 0.22 + 0.56 * vec2(kHash(cell + salt), kHash(cell + salt + 7.13));
    float period = 0.75 + 0.9 * kHash(cell + salt + 3.31);
    float phase = fract(t / period + kHash(cell + salt + 11.7));
    float alive = step(kHash(cell + salt + floor(t / period + kHash(cell + salt + 11.7)) * 0.37), uRain);
    vec2 d = q - center;
    float dist = length(d);
    float radius = phase * 0.46;
    float band = 1.0 - smoothstep(0.0, 0.07, abs(dist - radius));
    float fade = (1.0 - phase) * alive;
    float wave = sin((dist - radius) * 48.0) * band * fade;
    return vec3(normalize(d + 1e-4) * wave, band * fade);
}
// \u9F13\u70B9\u6D9F\u6F2A\u7684\u4E00\u5708\uFF1A\u4ECE uKickCenter \u8361\u5F00\u3001\u8D8A\u8D70\u8D8A\u5BBD\u8D8A\u6DE1\u7684\u73AF\uFF08\u6309\u5269\u4F59\u5BFF\u547D\u7684\u5E73\u65B9\u6DE1\uFF09\uFF0C\u8FD4\u56DE xz \u65B9\u5411\u7684\u6CD5\u7EBF\u6270\u52A8\u4E0E\u73AF\u7684\u4EAE\u5EA6\u3002
// \u7A7A\u7684\u4E00\u5708\u5E74\u9F84\u662F -1\uFF1A\u5148\u5939\u5230 0\uFF0Csmoothstep \u7684\u4E24\u7AEF\u4E0D\u4F1A\u5012\u8FC7\u6765\u3002
vec3 kKick(vec2 p, float age, float amp) {
    float a = max(age, 0.0);
    vec2 d = p - uKickCenter;
    float dist = length(d);
    float radius = a * ${qt.ripple.speed.toFixed(2)};
    float band = 1.0 - smoothstep(0.0, 0.18 + 0.3 * a, abs(dist - radius));
    float left = clamp(1.0 - a / ${qt.ripple.life.toFixed(2)}, 0.0, 1.0);
    float fade = amp * left * left * step(0.0, age);
    float wave = sin((dist - radius) * 7.0) * band * fade;
    return vec3(normalize(d + 1e-4) * wave, band * fade);
}
// \u5012\u5F71\u53D6\u6837\uFF1A\u6E7F\u8DEF\u9762\u4E0D\u662F\u955C\u5B50\u3002\u706F\u548C\u5B57\u5728\u6E7F\u8DEF\u9762\u4E0A\u62C9\u6210\u7AD6\u7740\u7684\u4E00\u9053\u9053\u5149\uFF08\u5012\u5F71\u8D34\u56FE\u548C\u753B\u9762\u540C\u4E00\u4E2A\u671D\u5411\uFF0C\u7AD6\u5411\u5C31\u662F v\uFF09\uFF0C
// \u6A2A\u5411\u53EA\u7CCA\u4E00\u70B9\u3002rough 0 \u662F\u6C34\u6D3C\uFF08\u77ED\u4E00\u70B9\u3001\u6E05\u695A\u4E00\u70B9\uFF09\uFF0C1 \u662F\u6C34\u6D3C\u5916\u7684\u6E7F\u819C\uFF08\u957F\u3001\u7CCA\uFF09\u3002
vec3 kReflect(vec2 uv, float rough) {
    float bias = mix(0.6, 1.8, rough);
    float reach = mix(10.0, 26.0, rough) / float(textureSize(uReflection, 0).y);
    vec3 sum = vec3(0.0);
    float total = 0.0;
    for (int i = -4; i <= 4; i++) {
        float t = float(i) / 4.0;
        float w = 1.0 - abs(t) * 0.75;
        sum += texture2D(uReflection, uv + vec2(0.0, t * reach), bias).rgb * w;
        total += w;
    }
    // \u4E00\u76CF\u706F\u644A\u6210\u4E00\u9053\u5149\u4EE5\u540E\u4E0D\u8BE5\u6697\u90A3\u4E48\u591A\uFF1A\u6309 0.6 \u500D\u7684\u6743\u91CD\u548C\u5F52\u4E00\uFF0C\u5149\u5E26\u6BD4\u5E73\u5747\u66F4\u4EAE\u4E00\u70B9\u3002
    return sum / (total * 0.6);
}
// \u96E8\u70B9\u6253\u5728\u8DEF\u9762\u4E0A\u7684\u95EA\u5149\uFF1A\u7EA6 7cm \u4E00\u683C\uFF0C\u683C\u91CC\u968F\u673A\u4E00\u70B9\uFF0C\u6BCF\u9694\u4E00\u9635\uFF08\u96E8\u70B9\u6253\u4E0B\u6765\uFF09\u4EAE\u4E00\u4E0B\u518D\u6697\u4E0B\u53BB\u3002
float kGlint(vec2 p, float t) {
    vec2 q = p * 14.0;
    vec2 cell = floor(q);
    float h = kHash(cell + 3.7);
    float period = 0.5 + h * 1.1;
    float beat = t / period + h * 7.0;
    float drop = floor(beat);
    vec2 center = cell + 0.2 + 0.6 * vec2(kHash(cell + drop * 0.71), kHash(cell + drop * 1.37 + 9.1));
    float d = length(q - center);
    float aa = fwidth(d) + 1e-4;
    return (1.0 - smoothstep(0.16 - aa, 0.16 + aa, d)) * (1.0 - fract(beat)) * step(0.45, h);
}
`,t1=`
// \u5E72\u4E14\u6CA1\u4E0B\u96E8\u65F6\u4E0B\u9762\u6574\u6BB5\uFF08\u6C34\u6D3C\u3001\u6D9F\u6F2A\u3001\u5012\u5F71\u53D6\u6837\u3001\u96E8\u70B9\u95EA\u5149\u3001\u9F13\u70B9\u6D9F\u6F2A\uFF09\u90FD\u4E58\u6210 0\uFF1A\u76F4\u63A5\u8DF3\u8FC7\uFF0C\u8DEF\u9762\u7167\u5E38\u662F outgoingLight\u3002
if (uWet > 0.0 || uRain > 0.0) {
    vec2 kp = vKWorld.xz;
    // \u5E72\u7684\u65F6\u5019\u6CA1\u6709\u6C34\u6D3C\uFF1B\u79EF\u96EA\u76D6\u4F4F\u6C34\u6D3C\u3002
    float puddle = kPuddle(kp) * smoothstep(0.15, 0.85, uWet) * (1.0 - min(1.0, uMachiSnow * 1.5));
    vec3 ripple = kRippleLayer(kp, 2.3, uTime, 0.0) + kRippleLayer(kp, 3.9, uTime * 1.13, 19.0) * 0.7;
    // \u9F13\u70B9\u6D9F\u6F2A\uFF1A\u6E7F\u7684\u5730\u65B9\u624D\u6709\uFF0C\u79EF\u96EA\u76D6\u4F4F\u5C31\u6CA1\u6709\u3002
    vec3 kick = vec3(0.0);
    if (any(greaterThan(uKickAmp, vec4(0.0)))) {
        kick = kKick(kp, uKickAge.x, uKickAmp.x) + kKick(kp, uKickAge.y, uKickAmp.y)
            + kKick(kp, uKickAge.z, uKickAmp.z) + kKick(kp, uKickAge.w, uKickAmp.w);
        kick *= smoothstep(${qt.ripple.wet[0].toFixed(2)}, ${qt.ripple.wet[1].toFixed(2)}, uWet) * (1.0 - min(1.0, uMachiSnow * 1.5));
    }
    vec4 rc = uReflectMatrix * vec4(vKWorld, 1.0);
    // \u8DEF\u9762\u4E0D\u5E73\uFF1A\u4E00\u5C42\u4F4E\u9891\u7684\u6270\u52A8\u8BA9\u5012\u5F71\u7684\u8F6E\u5ED3\u5F2F\u4E00\u5F2F\uFF0C\u6C34\u6D3C\u91CC\u5F2F\u5F97\u5C11\u3002
    vec2 wobble = vec2(kNoise(kp * 2.7 + 3.1), kNoise(kp * 2.7 - 11.4)) - 0.5;
    vec2 ruv = rc.xy / rc.w + ripple.xy * mix(0.004, 0.018, puddle) + wobble * mix(0.012, 0.005, puddle) + kick.xy * mix(0.09, 0.15, puddle);
    vec3 reflection = kReflect(ruv, 1.0 - puddle);
    // \u706F\u5E95\u4E0B\u624D\u95EA\uFF1A\u6309\u8FD9\u4E00\u70B9\u53D7\u7684\u76F4\u5C04\u5149\uFF08\u542B\u9AD8\u5149\uFF09\u4EAE\u5EA6\u3002
    float lit = dot(reflectedLight.directDiffuse, vec3(0.299, 0.587, 0.114));
    float glint = kGlint(kp, uTime) * uRain * smoothstep(0.03, 0.4, lit) * (1.0 - min(1.0, uMachiSnow * 1.5));
    // \u6C34\u6D3C\uFF1A\u538B\u6697\u3001\u6620\u5929\u7A7A\u3001\u6620\u5012\u5F71\uFF1B\u6C34\u6D3C\u5916\uFF1A\u4E00\u5C42\u6E7F\u819C\uFF0C\u6574\u7247\u90FD\u6620\u5F97\u51FA\u706F\uFF08\u62C9\u957F\u3001\u7CCA\u5F00\uFF09\u3002
    vec3 wet = outgoingLight * mix(1.0, 0.62, uWet) + reflection * uReflectStrength * 0.7 * uWet;
    vec3 pool = outgoingLight * 0.36 + uSky * 0.16 + reflection * uReflectStrength * 1.35 + ripple.z * uSky * 0.6;
    outgoingLight = mix(wet, pool, puddle) + glint * (vec3(lit) * 3.0 + reflection);
    outgoingLight += kick.z * (reflection * uReflectStrength * 3.6 + uSky * 2.4 + 0.24) * mix(0.6, 1.0, puddle);
}
`,hg=.75,Bh=class{constructor(e,t,n){this.blend=t;this.snow=n;this.gradient=e.gradient,this.asphalt=e.track(this.create("asphalt",0)),this.concrete=e.track(this.create("concrete",.08))}blend;snow;uniforms={uTime:{value:0},uReflection:{value:null},uReflectMatrix:{value:new Ve},uPuddleOffset:{value:new Y},uPuddleAmount:{value:.6},uRain:{value:.75},uWet:{value:1},uSky:{value:new re},uReflectStrength:{value:hg},uKickCenter:{value:new Y},uKickAge:{value:new qe(-1,-1,-1,-1)},uKickAmp:{value:new qe}};asphalt;concrete;gradient;create(e,t){let n=new Pn({color:this.blend.get(e),gradientMap:this.gradient});return n.name=`machi:wet:${e}`,n.onBeforeCompile=r=>{Dh(r,this.snow),Ih(r,this.snow,Jn.ground),Object.assign(r.uniforms,this.uniforms,{uPuddleBias:{value:t}}),r.vertexShader=r.vertexShader.replace("#include <common>",`#include <common>
varying vec3 vKWorld;`).replace("#include <worldpos_vertex>",`#include <worldpos_vertex>
vKWorld = (modelMatrix * vec4(transformed, 1.0)).xyz;`),r.fragmentShader=r.fragmentShader.replace("#include <common>",`#include <common>
${e1}`).replace("#include <opaque_fragment>",`${t1}
#include <opaque_fragment>`)},n.customProgramCacheKey=()=>`machi-wet-${t}`,n}setKicks(e,t,n){this.uniforms.uKickCenter.value.set(e,t),this.uniforms.uKickAge.value.set(n[0],n[2],n[4],n[6]),this.uniforms.uKickAmp.value.set(n[1],n[3],n[5],n[7])}setReflections(e){this.uniforms.uReflectStrength.value=e?hg:0}syncColors(){this.asphalt.color.copy(this.blend.get("asphalt")),this.concrete.color.copy(this.blend.get("concrete")),this.uniforms.uSky.value.copy(this.blend.get("skyBottom"))}};var _o={name:"CopyShader",uniforms:{tDiffuse:{value:null},opacity:{value:1}},vertexShader:`

		varying vec2 vUv;

		void main() {

			vUv = uv;
			gl_Position = projectionMatrix * modelViewMatrix * vec4( position, 1.0 );

		}`,fragmentShader:`

		uniform float opacity;

		uniform sampler2D tDiffuse;

		varying vec2 vUv;

		void main() {

			vec4 texel = texture2D( tDiffuse, vUv );
			gl_FragColor = opacity * texel;


		}`};var Vn=class{constructor(){this.isPass=!0,this.enabled=!0,this.needsSwap=!0,this.clear=!1,this.renderToScreen=!1}setSize(){}render(){console.error("THREE.Pass: .render() must be implemented in derived pass.")}dispose(){}},n1=new si(-1,1,1,-1,0,1),ff=class extends Dt{constructor(){super(),this.setAttribute("position",new tt([-1,3,0,-1,-1,0,3,-1,0],3)),this.setAttribute("uv",new tt([0,2,0,0,2,0],2))}},i1=new ff,Qn=class{constructor(e){this._mesh=new Ae(i1,e)}dispose(){this._mesh.geometry.dispose()}render(e){e.render(this._mesh,n1)}get material(){return this._mesh.material}set material(e){this._mesh.material=e}};var To=class extends Vn{constructor(e,t="tDiffuse"){super(),this.textureID=t,this.uniforms=null,this.material=null,e instanceof at?(this.uniforms=e.uniforms,this.material=e):e&&(this.uniforms=Vi.clone(e.uniforms),this.material=new at({name:e.name!==void 0?e.name:"unspecified",defines:Object.assign({},e.defines),uniforms:this.uniforms,vertexShader:e.vertexShader,fragmentShader:e.fragmentShader})),this._fsQuad=new Qn(this.material)}render(e,t,n){this.uniforms[this.textureID]&&(this.uniforms[this.textureID].value=n.texture),this._fsQuad.material=this.material,this.renderToScreen?(e.setRenderTarget(null),this._fsQuad.render(e)):(e.setRenderTarget(t),this.clear&&e.clear(e.autoClearColor,e.autoClearDepth,e.autoClearStencil),this._fsQuad.render(e))}dispose(){this.material.dispose(),this._fsQuad.dispose()}};var Ha=class extends Vn{constructor(e,t){super(),this.scene=e,this.camera=t,this.clear=!0,this.needsSwap=!1,this.inverse=!1}render(e,t,n){let r=e.getContext(),s=e.state;s.buffers.color.setMask(!1),s.buffers.depth.setMask(!1),s.buffers.color.setLocked(!0),s.buffers.depth.setLocked(!0);let o,a;this.inverse?(o=0,a=1):(o=1,a=0),s.buffers.stencil.setTest(!0),s.buffers.stencil.setOp(r.REPLACE,r.REPLACE,r.REPLACE),s.buffers.stencil.setFunc(r.ALWAYS,o,4294967295),s.buffers.stencil.setClear(a),s.buffers.stencil.setLocked(!0),e.setRenderTarget(n),this.clear&&e.clear(),e.render(this.scene,this.camera),e.setRenderTarget(t),this.clear&&e.clear(),e.render(this.scene,this.camera),s.buffers.color.setLocked(!1),s.buffers.depth.setLocked(!1),s.buffers.color.setMask(!0),s.buffers.depth.setMask(!0),s.buffers.stencil.setLocked(!1),s.buffers.stencil.setFunc(r.EQUAL,1,4294967295),s.buffers.stencil.setOp(r.KEEP,r.KEEP,r.KEEP),s.buffers.stencil.setLocked(!0)}},Fh=class extends Vn{constructor(){super(),this.needsSwap=!1}render(e){e.state.buffers.stencil.setLocked(!1),e.state.buffers.stencil.setTest(!1)}};var Nh=class{constructor(e,t){if(this.renderer=e,this._pixelRatio=e.getPixelRatio(),t===void 0){let n=e.getSize(new Y);this._width=n.width,this._height=n.height,t=new Nt(this._width*this._pixelRatio,this._height*this._pixelRatio,{type:Kt}),t.texture.name="EffectComposer.rt1"}else this._width=t.width,this._height=t.height;this.renderTarget1=t,this.renderTarget2=t.clone(),this.renderTarget2.texture.name="EffectComposer.rt2",this.writeBuffer=this.renderTarget1,this.readBuffer=this.renderTarget2,this.renderToScreen=!0,this.passes=[],this.copyPass=new To(_o),this.copyPass.material.blending=Ai,this.timer=new Ta}swapBuffers(){let e=this.readBuffer;this.readBuffer=this.writeBuffer,this.writeBuffer=e}addPass(e){this.passes.push(e),e.setSize(this._width*this._pixelRatio,this._height*this._pixelRatio)}insertPass(e,t){this.passes.splice(t,0,e),e.setSize(this._width*this._pixelRatio,this._height*this._pixelRatio)}removePass(e){let t=this.passes.indexOf(e);t!==-1&&this.passes.splice(t,1)}isLastEnabledPass(e){for(let t=e+1;t<this.passes.length;t++)if(this.passes[t].enabled)return!1;return!0}render(e){this.timer.update(),e===void 0&&(e=this.timer.getDelta());let t=this.renderer.getRenderTarget(),n=!1;for(let r=0,s=this.passes.length;r<s;r++){let o=this.passes[r];if(o.enabled!==!1){if(o.renderToScreen=this.renderToScreen&&this.isLastEnabledPass(r),o.render(this.renderer,this.writeBuffer,this.readBuffer,e,n),o.needsSwap){if(n){let a=this.renderer.getContext(),l=this.renderer.state.buffers.stencil;l.setFunc(a.NOTEQUAL,1,4294967295),this.copyPass.render(this.renderer,this.writeBuffer,this.readBuffer,e),l.setFunc(a.EQUAL,1,4294967295)}this.swapBuffers()}Ha!==void 0&&(o instanceof Ha?n=!0:o instanceof Fh&&(n=!1))}}this.renderer.setRenderTarget(t)}reset(e){if(e===void 0){let t=this.renderer.getSize(new Y);this._pixelRatio=this.renderer.getPixelRatio(),this._width=t.width,this._height=t.height,e=this.renderTarget1.clone(),e.setSize(this._width*this._pixelRatio,this._height*this._pixelRatio)}this.renderTarget1.dispose(),this.renderTarget2.dispose(),this.renderTarget1=e,this.renderTarget2=e.clone(),this.writeBuffer=this.renderTarget1,this.readBuffer=this.renderTarget2}setSize(e,t){this._width=e,this._height=t;let n=this._width*this._pixelRatio,r=this._height*this._pixelRatio;this.renderTarget1.setSize(n,r),this.renderTarget2.setSize(n,r);for(let s=0;s<this.passes.length;s++)this.passes[s].setSize(n,r)}setPixelRatio(e){this._pixelRatio=e,this.setSize(this._width,this._height)}dispose(){this.renderTarget1.dispose(),this.renderTarget2.dispose(),this.copyPass.dispose()}};var ug={name:"FXAAShader",uniforms:{tDiffuse:{value:null},resolution:{value:new Y(1/1024,1/512)}},vertexShader:`

		varying vec2 vUv;

		void main() {

			vUv = uv;
			gl_Position = projectionMatrix * modelViewMatrix * vec4( position, 1.0 );

		}`,fragmentShader:`

		uniform sampler2D tDiffuse;
		uniform vec2 resolution;
		varying vec2 vUv;

		#define EDGE_STEP_COUNT 6
		#define EDGE_GUESS 8.0
		#define EDGE_STEPS 1.0, 1.5, 2.0, 2.0, 2.0, 4.0
		const float edgeSteps[EDGE_STEP_COUNT] = float[EDGE_STEP_COUNT]( EDGE_STEPS );

		float _ContrastThreshold = 0.0312;
		float _RelativeThreshold = 0.063;
		float _SubpixelBlending = 1.0;

		vec4 Sample( sampler2D  tex2D, vec2 uv ) {

			return texture( tex2D, uv );

		}

		float SampleLuminance( sampler2D tex2D, vec2 uv ) {

			return dot( Sample( tex2D, uv ).rgb, vec3( 0.3, 0.59, 0.11 ) );

		}

		float SampleLuminance( sampler2D tex2D, vec2 texSize, vec2 uv, float uOffset, float vOffset ) {

			uv += texSize * vec2(uOffset, vOffset);
			return SampleLuminance(tex2D, uv);

		}

		struct LuminanceData {

			float m, n, e, s, w;
			float ne, nw, se, sw;
			float highest, lowest, contrast;

		};

		LuminanceData SampleLuminanceNeighborhood( sampler2D tex2D, vec2 texSize, vec2 uv ) {

			LuminanceData l;
			l.m = SampleLuminance( tex2D, uv );
			l.n = SampleLuminance( tex2D, texSize, uv,  0.0,  1.0 );
			l.e = SampleLuminance( tex2D, texSize, uv,  1.0,  0.0 );
			l.s = SampleLuminance( tex2D, texSize, uv,  0.0, -1.0 );
			l.w = SampleLuminance( tex2D, texSize, uv, -1.0,  0.0 );

			l.ne = SampleLuminance( tex2D, texSize, uv,  1.0,  1.0 );
			l.nw = SampleLuminance( tex2D, texSize, uv, -1.0,  1.0 );
			l.se = SampleLuminance( tex2D, texSize, uv,  1.0, -1.0 );
			l.sw = SampleLuminance( tex2D, texSize, uv, -1.0, -1.0 );

			l.highest = max( max( max( max( l.n, l.e ), l.s ), l.w ), l.m );
			l.lowest = min( min( min( min( l.n, l.e ), l.s ), l.w ), l.m );
			l.contrast = l.highest - l.lowest;
			return l;

		}

		bool ShouldSkipPixel( LuminanceData l ) {

			float threshold = max( _ContrastThreshold, _RelativeThreshold * l.highest );
			return l.contrast < threshold;

		}

		float DeterminePixelBlendFactor( LuminanceData l ) {

			float f = 2.0 * ( l.n + l.e + l.s + l.w );
			f += l.ne + l.nw + l.se + l.sw;
			f *= 1.0 / 12.0;
			f = abs( f - l.m );
			f = clamp( f / l.contrast, 0.0, 1.0 );

			float blendFactor = smoothstep( 0.0, 1.0, f );
			return blendFactor * blendFactor * _SubpixelBlending;

		}

		struct EdgeData {

			bool isHorizontal;
			float pixelStep;
			float oppositeLuminance, gradient;

		};

		EdgeData DetermineEdge( vec2 texSize, LuminanceData l ) {

			EdgeData e;
			float horizontal =
				abs( l.n + l.s - 2.0 * l.m ) * 2.0 +
				abs( l.ne + l.se - 2.0 * l.e ) +
				abs( l.nw + l.sw - 2.0 * l.w );
			float vertical =
				abs( l.e + l.w - 2.0 * l.m ) * 2.0 +
				abs( l.ne + l.nw - 2.0 * l.n ) +
				abs( l.se + l.sw - 2.0 * l.s );
			e.isHorizontal = horizontal >= vertical;

			float pLuminance = e.isHorizontal ? l.n : l.e;
			float nLuminance = e.isHorizontal ? l.s : l.w;
			float pGradient = abs( pLuminance - l.m );
			float nGradient = abs( nLuminance - l.m );

			e.pixelStep = e.isHorizontal ? texSize.y : texSize.x;

			if (pGradient < nGradient) {

				e.pixelStep = -e.pixelStep;
				e.oppositeLuminance = nLuminance;
				e.gradient = nGradient;

			} else {

				e.oppositeLuminance = pLuminance;
				e.gradient = pGradient;

			}

			return e;

		}

		float DetermineEdgeBlendFactor( sampler2D  tex2D, vec2 texSize, LuminanceData l, EdgeData e, vec2 uv ) {

			vec2 uvEdge = uv;
			vec2 edgeStep;
			if (e.isHorizontal) {

				uvEdge.y += e.pixelStep * 0.5;
				edgeStep = vec2( texSize.x, 0.0 );

			} else {

				uvEdge.x += e.pixelStep * 0.5;
				edgeStep = vec2( 0.0, texSize.y );

			}

			float edgeLuminance = ( l.m + e.oppositeLuminance ) * 0.5;
			float gradientThreshold = e.gradient * 0.25;

			vec2 puv = uvEdge + edgeStep * edgeSteps[0];
			float pLuminanceDelta = SampleLuminance( tex2D, puv ) - edgeLuminance;
			bool pAtEnd = abs( pLuminanceDelta ) >= gradientThreshold;

			for ( int i = 1; i < EDGE_STEP_COUNT && !pAtEnd; i++ ) {

				puv += edgeStep * edgeSteps[i];
				pLuminanceDelta = SampleLuminance( tex2D, puv ) - edgeLuminance;
				pAtEnd = abs( pLuminanceDelta ) >= gradientThreshold;

			}

			if ( !pAtEnd ) {

				puv += edgeStep * EDGE_GUESS;

			}

			vec2 nuv = uvEdge - edgeStep * edgeSteps[0];
			float nLuminanceDelta = SampleLuminance( tex2D, nuv ) - edgeLuminance;
			bool nAtEnd = abs( nLuminanceDelta ) >= gradientThreshold;

			for ( int i = 1; i < EDGE_STEP_COUNT && !nAtEnd; i++ ) {

				nuv -= edgeStep * edgeSteps[i];
				nLuminanceDelta = SampleLuminance( tex2D, nuv ) - edgeLuminance;
				nAtEnd = abs( nLuminanceDelta ) >= gradientThreshold;

			}

			if ( !nAtEnd ) {

				nuv -= edgeStep * EDGE_GUESS;

			}

			float pDistance, nDistance;
			if ( e.isHorizontal ) {

				pDistance = puv.x - uv.x;
				nDistance = uv.x - nuv.x;

			} else {

				pDistance = puv.y - uv.y;
				nDistance = uv.y - nuv.y;

			}

			float shortestDistance;
			bool deltaSign;
			if ( pDistance <= nDistance ) {

				shortestDistance = pDistance;
				deltaSign = pLuminanceDelta >= 0.0;

			} else {

				shortestDistance = nDistance;
				deltaSign = nLuminanceDelta >= 0.0;

			}

			if ( deltaSign == ( l.m - edgeLuminance >= 0.0 ) ) {

				return 0.0;

			}

			return 0.5 - shortestDistance / ( pDistance + nDistance );

		}

		vec4 ApplyFXAA( sampler2D  tex2D, vec2 texSize, vec2 uv ) {

			LuminanceData luminance = SampleLuminanceNeighborhood( tex2D, texSize, uv );
			if ( ShouldSkipPixel( luminance ) ) {

				return Sample( tex2D, uv );

			}

			float pixelBlend = DeterminePixelBlendFactor( luminance );
			EdgeData edge = DetermineEdge( texSize, luminance );
			float edgeBlend = DetermineEdgeBlendFactor( tex2D, texSize, luminance, edge, uv );
			float finalBlend = max( pixelBlend, edgeBlend );

			if (edge.isHorizontal) {

				uv.y += edge.pixelStep * finalBlend;

			} else {

				uv.x += edge.pixelStep * finalBlend;

			}

			return Sample( tex2D, uv );

		}

		void main() {

			gl_FragColor = ApplyFXAA( tDiffuse, resolution.xy, vUv );

		}`};var Oh=class extends To{constructor(){super(ug)}setSize(e,t){this.material.uniforms.resolution.value.set(1/e,1/t)}};var za={name:"SMAAEdgesShader",defines:{SMAA_THRESHOLD:"0.1"},uniforms:{tDiffuse:{value:null},resolution:{value:new Y(1/1024,1/512)}},vertexShader:`

		uniform vec2 resolution;

		varying vec2 vUv;
		varying vec4 vOffset[ 3 ];

		void SMAAEdgeDetectionVS( vec2 texcoord ) {
			vOffset[ 0 ] = texcoord.xyxy + resolution.xyxy * vec4( -1.0, 0.0, 0.0,  1.0 ); // WebGL port note: Changed sign in W component
			vOffset[ 1 ] = texcoord.xyxy + resolution.xyxy * vec4(  1.0, 0.0, 0.0, -1.0 ); // WebGL port note: Changed sign in W component
			vOffset[ 2 ] = texcoord.xyxy + resolution.xyxy * vec4( -2.0, 0.0, 0.0,  2.0 ); // WebGL port note: Changed sign in W component
		}

		void main() {

			vUv = uv;

			SMAAEdgeDetectionVS( vUv );

			gl_Position = projectionMatrix * modelViewMatrix * vec4( position, 1.0 );

		}`,fragmentShader:`

		uniform sampler2D tDiffuse;

		varying vec2 vUv;
		varying vec4 vOffset[ 3 ];

		vec4 SMAAColorEdgeDetectionPS( vec2 texcoord, vec4 offset[3], sampler2D colorTex ) {
			vec2 threshold = vec2( SMAA_THRESHOLD, SMAA_THRESHOLD );

			// Calculate color deltas:
			vec4 delta;
			vec3 C = texture2D( colorTex, texcoord ).rgb;

			vec3 Cleft = texture2D( colorTex, offset[0].xy ).rgb;
			vec3 t = abs( C - Cleft );
			delta.x = max( max( t.r, t.g ), t.b );

			vec3 Ctop = texture2D( colorTex, offset[0].zw ).rgb;
			t = abs( C - Ctop );
			delta.y = max( max( t.r, t.g ), t.b );

			// We do the usual threshold:
			vec2 edges = step( threshold, delta.xy );

			// Then discard if there is no edge:
			if ( dot( edges, vec2( 1.0, 1.0 ) ) == 0.0 )
				discard;

			// Calculate right and bottom deltas:
			vec3 Cright = texture2D( colorTex, offset[1].xy ).rgb;
			t = abs( C - Cright );
			delta.z = max( max( t.r, t.g ), t.b );

			vec3 Cbottom  = texture2D( colorTex, offset[1].zw ).rgb;
			t = abs( C - Cbottom );
			delta.w = max( max( t.r, t.g ), t.b );

			// Calculate the maximum delta in the direct neighborhood:
			float maxDelta = max( max( max( delta.x, delta.y ), delta.z ), delta.w );

			// Calculate left-left and top-top deltas:
			vec3 Cleftleft  = texture2D( colorTex, offset[2].xy ).rgb;
			t = abs( C - Cleftleft );
			delta.z = max( max( t.r, t.g ), t.b );

			vec3 Ctoptop = texture2D( colorTex, offset[2].zw ).rgb;
			t = abs( C - Ctoptop );
			delta.w = max( max( t.r, t.g ), t.b );

			// Calculate the final maximum delta:
			maxDelta = max( max( maxDelta, delta.z ), delta.w );

			// Local contrast adaptation in action:
			edges.xy *= step( 0.5 * maxDelta, delta.xy );

			return vec4( edges, 0.0, 0.0 );
		}

		void main() {

			gl_FragColor = SMAAColorEdgeDetectionPS( vUv, vOffset, tDiffuse );

		}`},ka={name:"SMAAWeightsShader",defines:{SMAA_MAX_SEARCH_STEPS:"8",SMAA_AREATEX_MAX_DISTANCE:"16",SMAA_AREATEX_PIXEL_SIZE:"( 1.0 / vec2( 160.0, 560.0 ) )",SMAA_AREATEX_SUBTEX_SIZE:"( 1.0 / 7.0 )"},uniforms:{tDiffuse:{value:null},tArea:{value:null},tSearch:{value:null},resolution:{value:new Y(1/1024,1/512)}},vertexShader:`

		uniform vec2 resolution;

		varying vec2 vUv;
		varying vec4 vOffset[ 3 ];
		varying vec2 vPixcoord;

		void SMAABlendingWeightCalculationVS( vec2 texcoord ) {
			vPixcoord = texcoord / resolution;

			// We will use these offsets for the searches later on (see @PSEUDO_GATHER4):
			vOffset[ 0 ] = texcoord.xyxy + resolution.xyxy * vec4( -0.25, 0.125, 1.25, 0.125 ); // WebGL port note: Changed sign in Y and W components
			vOffset[ 1 ] = texcoord.xyxy + resolution.xyxy * vec4( -0.125, 0.25, -0.125, -1.25 ); // WebGL port note: Changed sign in Y and W components

			// And these for the searches, they indicate the ends of the loops:
			vOffset[ 2 ] = vec4( vOffset[ 0 ].xz, vOffset[ 1 ].yw ) + vec4( -2.0, 2.0, -2.0, 2.0 ) * resolution.xxyy * float( SMAA_MAX_SEARCH_STEPS );

		}

		void main() {

			vUv = uv;

			SMAABlendingWeightCalculationVS( vUv );

			gl_Position = projectionMatrix * modelViewMatrix * vec4( position, 1.0 );

		}`,fragmentShader:`

		#define SMAASampleLevelZeroOffset( tex, coord, offset ) texture2D( tex, coord + float( offset ) * resolution, 0.0 )

		uniform sampler2D tDiffuse;
		uniform sampler2D tArea;
		uniform sampler2D tSearch;
		uniform vec2 resolution;

		varying vec2 vUv;
		varying vec4 vOffset[3];
		varying vec2 vPixcoord;

		#if __VERSION__ == 100
		vec2 round( vec2 x ) {
			return sign( x ) * floor( abs( x ) + 0.5 );
		}
		#endif

		float SMAASearchLength( sampler2D searchTex, vec2 e, float bias, float scale ) {
			// Not required if searchTex accesses are set to point:
			// float2 SEARCH_TEX_PIXEL_SIZE = 1.0 / float2(66.0, 33.0);
			// e = float2(bias, 0.0) + 0.5 * SEARCH_TEX_PIXEL_SIZE +
			//     e * float2(scale, 1.0) * float2(64.0, 32.0) * SEARCH_TEX_PIXEL_SIZE;
			e.r = bias + e.r * scale;
			return 255.0 * texture2D( searchTex, e, 0.0 ).r;
		}

		float SMAASearchXLeft( sampler2D edgesTex, sampler2D searchTex, vec2 texcoord, float end ) {
			/**
				* @PSEUDO_GATHER4
				* This texcoord has been offset by (-0.25, -0.125) in the vertex shader to
				* sample between edge, thus fetching four edges in a row.
				* Sampling with different offsets in each direction allows to disambiguate
				* which edges are active from the four fetched ones.
				*/
			vec2 e = vec2( 0.0, 1.0 );

			for ( int i = 0; i < SMAA_MAX_SEARCH_STEPS; i ++ ) { // WebGL port note: Changed while to for
				e = texture2D( edgesTex, texcoord, 0.0 ).rg;
				texcoord -= vec2( 2.0, 0.0 ) * resolution;
				if ( ! ( texcoord.x > end && e.g > 0.8281 && e.r == 0.0 ) ) break;
			}

			// We correct the previous (-0.25, -0.125) offset we applied:
			texcoord.x += 0.25 * resolution.x;

			// The searches are bias by 1, so adjust the coords accordingly:
			texcoord.x += resolution.x;

			// Disambiguate the length added by the last step:
			texcoord.x += 2.0 * resolution.x; // Undo last step
			texcoord.x -= resolution.x * SMAASearchLength(searchTex, e, 0.0, 0.5);

			return texcoord.x;
		}

		float SMAASearchXRight( sampler2D edgesTex, sampler2D searchTex, vec2 texcoord, float end ) {
			vec2 e = vec2( 0.0, 1.0 );

			for ( int i = 0; i < SMAA_MAX_SEARCH_STEPS; i ++ ) { // WebGL port note: Changed while to for
				e = texture2D( edgesTex, texcoord, 0.0 ).rg;
				texcoord += vec2( 2.0, 0.0 ) * resolution;
				if ( ! ( texcoord.x < end && e.g > 0.8281 && e.r == 0.0 ) ) break;
			}

			texcoord.x -= 0.25 * resolution.x;
			texcoord.x -= resolution.x;
			texcoord.x -= 2.0 * resolution.x;
			texcoord.x += resolution.x * SMAASearchLength( searchTex, e, 0.5, 0.5 );

			return texcoord.x;
		}

		float SMAASearchYUp( sampler2D edgesTex, sampler2D searchTex, vec2 texcoord, float end ) {
			vec2 e = vec2( 1.0, 0.0 );

			for ( int i = 0; i < SMAA_MAX_SEARCH_STEPS; i ++ ) { // WebGL port note: Changed while to for
				e = texture2D( edgesTex, texcoord, 0.0 ).rg;
				texcoord += vec2( 0.0, 2.0 ) * resolution; // WebGL port note: Changed sign
				if ( ! ( texcoord.y > end && e.r > 0.8281 && e.g == 0.0 ) ) break;
			}

			texcoord.y -= 0.25 * resolution.y; // WebGL port note: Changed sign
			texcoord.y -= resolution.y; // WebGL port note: Changed sign
			texcoord.y -= 2.0 * resolution.y; // WebGL port note: Changed sign
			texcoord.y += resolution.y * SMAASearchLength( searchTex, e.gr, 0.0, 0.5 ); // WebGL port note: Changed sign

			return texcoord.y;
		}

		float SMAASearchYDown( sampler2D edgesTex, sampler2D searchTex, vec2 texcoord, float end ) {
			vec2 e = vec2( 1.0, 0.0 );

			for ( int i = 0; i < SMAA_MAX_SEARCH_STEPS; i ++ ) { // WebGL port note: Changed while to for
				e = texture2D( edgesTex, texcoord, 0.0 ).rg;
				texcoord -= vec2( 0.0, 2.0 ) * resolution; // WebGL port note: Changed sign
				if ( ! ( texcoord.y < end && e.r > 0.8281 && e.g == 0.0 ) ) break;
			}

			texcoord.y += 0.25 * resolution.y; // WebGL port note: Changed sign
			texcoord.y += resolution.y; // WebGL port note: Changed sign
			texcoord.y += 2.0 * resolution.y; // WebGL port note: Changed sign
			texcoord.y -= resolution.y * SMAASearchLength( searchTex, e.gr, 0.5, 0.5 ); // WebGL port note: Changed sign

			return texcoord.y;
		}

		vec2 SMAAArea( sampler2D areaTex, vec2 dist, float e1, float e2, float offset ) {
			// Rounding prevents precision errors of bilinear filtering:
			vec2 texcoord = float( SMAA_AREATEX_MAX_DISTANCE ) * round( 4.0 * vec2( e1, e2 ) ) + dist;

			// We do a scale and bias for mapping to texel space:
			texcoord = SMAA_AREATEX_PIXEL_SIZE * texcoord + ( 0.5 * SMAA_AREATEX_PIXEL_SIZE );

			// Move to proper place, according to the subpixel offset:
			texcoord.y += SMAA_AREATEX_SUBTEX_SIZE * offset;

			return texture2D( areaTex, texcoord, 0.0 ).rg;
		}

		vec4 SMAABlendingWeightCalculationPS( vec2 texcoord, vec2 pixcoord, vec4 offset[ 3 ], sampler2D edgesTex, sampler2D areaTex, sampler2D searchTex, ivec4 subsampleIndices ) {
			vec4 weights = vec4( 0.0, 0.0, 0.0, 0.0 );

			vec2 e = texture2D( edgesTex, texcoord ).rg;

			if ( e.g > 0.0 ) { // Edge at north
				vec2 d;

				// Find the distance to the left:
				vec2 coords;
				coords.x = SMAASearchXLeft( edgesTex, searchTex, offset[ 0 ].xy, offset[ 2 ].x );
				coords.y = offset[ 1 ].y; // offset[1].y = texcoord.y - 0.25 * resolution.y (@CROSSING_OFFSET)
				d.x = coords.x;

				// Now fetch the left crossing edges, two at a time using bilinear
				// filtering. Sampling at -0.25 (see @CROSSING_OFFSET) enables to
				// discern what value each edge has:
				float e1 = texture2D( edgesTex, coords, 0.0 ).r;

				// Find the distance to the right:
				coords.x = SMAASearchXRight( edgesTex, searchTex, offset[ 0 ].zw, offset[ 2 ].y );
				d.y = coords.x;

				// We want the distances to be in pixel units (doing this here allow to
				// better interleave arithmetic and memory accesses):
				d = d / resolution.x - pixcoord.x;

				// SMAAArea below needs a sqrt, as the areas texture is compressed
				// quadratically:
				vec2 sqrt_d = sqrt( abs( d ) );

				// Fetch the right crossing edges:
				coords.y -= 1.0 * resolution.y; // WebGL port note: Added
				float e2 = SMAASampleLevelZeroOffset( edgesTex, coords, ivec2( 1, 0 ) ).r;

				// Ok, we know how this pattern looks like, now it is time for getting
				// the actual area:
				weights.rg = SMAAArea( areaTex, sqrt_d, e1, e2, float( subsampleIndices.y ) );
			}

			if ( e.r > 0.0 ) { // Edge at west
				vec2 d;

				// Find the distance to the top:
				vec2 coords;

				coords.y = SMAASearchYUp( edgesTex, searchTex, offset[ 1 ].xy, offset[ 2 ].z );
				coords.x = offset[ 0 ].x; // offset[1].x = texcoord.x - 0.25 * resolution.x;
				d.x = coords.y;

				// Fetch the top crossing edges:
				float e1 = texture2D( edgesTex, coords, 0.0 ).g;

				// Find the distance to the bottom:
				coords.y = SMAASearchYDown( edgesTex, searchTex, offset[ 1 ].zw, offset[ 2 ].w );
				d.y = coords.y;

				// We want the distances to be in pixel units:
				d = d / resolution.y - pixcoord.y;

				// SMAAArea below needs a sqrt, as the areas texture is compressed
				// quadratically:
				vec2 sqrt_d = sqrt( abs( d ) );

				// Fetch the bottom crossing edges:
				coords.y -= 1.0 * resolution.y; // WebGL port note: Added
				float e2 = SMAASampleLevelZeroOffset( edgesTex, coords, ivec2( 0, 1 ) ).g;

				// Get the area for this direction:
				weights.ba = SMAAArea( areaTex, sqrt_d, e1, e2, float( subsampleIndices.x ) );
			}

			return weights;
		}

		void main() {

			gl_FragColor = SMAABlendingWeightCalculationPS( vUv, vPixcoord, vOffset, tDiffuse, tArea, tSearch, ivec4( 0.0 ) );

		}`},Uh={name:"SMAABlendShader",uniforms:{tDiffuse:{value:null},tColor:{value:null},resolution:{value:new Y(1/1024,1/512)}},vertexShader:`

		uniform vec2 resolution;

		varying vec2 vUv;
		varying vec4 vOffset[ 2 ];

		void SMAANeighborhoodBlendingVS( vec2 texcoord ) {
			vOffset[ 0 ] = texcoord.xyxy + resolution.xyxy * vec4( -1.0, 0.0, 0.0, 1.0 ); // WebGL port note: Changed sign in W component
			vOffset[ 1 ] = texcoord.xyxy + resolution.xyxy * vec4( 1.0, 0.0, 0.0, -1.0 ); // WebGL port note: Changed sign in W component
		}

		void main() {

			vUv = uv;

			SMAANeighborhoodBlendingVS( vUv );

			gl_Position = projectionMatrix * modelViewMatrix * vec4( position, 1.0 );

		}`,fragmentShader:`

		uniform sampler2D tDiffuse;
		uniform sampler2D tColor;
		uniform vec2 resolution;

		varying vec2 vUv;
		varying vec4 vOffset[ 2 ];

		vec4 SMAANeighborhoodBlendingPS( vec2 texcoord, vec4 offset[ 2 ], sampler2D colorTex, sampler2D blendTex ) {
			// Fetch the blending weights for current pixel:
			vec4 a;
			a.xz = texture2D( blendTex, texcoord ).xz;
			a.y = texture2D( blendTex, offset[ 1 ].zw ).g;
			a.w = texture2D( blendTex, offset[ 1 ].xy ).a;

			// Is there any blending weight with a value greater than 0.0?
			if ( dot(a, vec4( 1.0, 1.0, 1.0, 1.0 )) < 1e-5 ) {
				return texture2D( colorTex, texcoord, 0.0 );
			} else {
				// Up to 4 lines can be crossing a pixel (one through each edge). We
				// favor blending by choosing the line with the maximum weight for each
				// direction:
				vec2 offset;
				offset.x = a.a > a.b ? a.a : -a.b; // left vs. right
				offset.y = a.g > a.r ? -a.g : a.r; // top vs. bottom // WebGL port note: Changed signs

				// Then we go in the direction that has the maximum weight:
				if ( abs( offset.x ) > abs( offset.y )) { // horizontal vs. vertical
					offset.y = 0.0;
				} else {
					offset.x = 0.0;
				}

				// Fetch the opposite color and lerp by hand:
				vec4 C = texture2D( colorTex, texcoord, 0.0 );
				texcoord += sign( offset ) * resolution;
				vec4 Cop = texture2D( colorTex, texcoord, 0.0 );
				float s = abs( offset.x ) > abs( offset.y ) ? abs( offset.x ) : abs( offset.y );

				// WebGL port note: Added gamma correction
				C.xyz = pow(C.xyz, vec3(2.2));
				Cop.xyz = pow(Cop.xyz, vec3(2.2));
				vec4 mixed = mix(C, Cop, s);
				mixed.xyz = pow(mixed.xyz, vec3(1.0 / 2.2));

				return mixed;
			}
		}

		void main() {

			gl_FragColor = SMAANeighborhoodBlendingPS( vUv, vOffset, tColor, tDiffuse );

		}`};var Hh=class extends Vn{constructor(){super(),this._edgesRT=new Nt(1,1,{depthBuffer:!1,type:Kt}),this._edgesRT.texture.name="SMAAPass.edges",this._weightsRT=new Nt(1,1,{depthBuffer:!1,type:Kt}),this._weightsRT.texture.name="SMAAPass.weights";let e=this,t=new Image;t.src=this._getAreaTexture(),t.onload=function(){e._areaTexture.needsUpdate=!0},this._areaTexture=new Tn,this._areaTexture.name="SMAAPass.area",this._areaTexture.image=t,this._areaTexture.minFilter=xn,this._areaTexture.generateMipmaps=!1,this._areaTexture.flipY=!1;let n=new Image;n.src=this._getSearchTexture(),n.onload=function(){e._searchTexture.needsUpdate=!0},this._searchTexture=new Tn,this._searchTexture.name="SMAAPass.search",this._searchTexture.image=n,this._searchTexture.magFilter=Zt,this._searchTexture.minFilter=Zt,this._searchTexture.generateMipmaps=!1,this._searchTexture.flipY=!1,this._uniformsEdges=Vi.clone(za.uniforms),this._materialEdges=new at({defines:Object.assign({},za.defines),uniforms:this._uniformsEdges,vertexShader:za.vertexShader,fragmentShader:za.fragmentShader}),this._uniformsWeights=Vi.clone(ka.uniforms),this._uniformsWeights.tDiffuse.value=this._edgesRT.texture,this._uniformsWeights.tArea.value=this._areaTexture,this._uniformsWeights.tSearch.value=this._searchTexture,this._materialWeights=new at({defines:Object.assign({},ka.defines),uniforms:this._uniformsWeights,vertexShader:ka.vertexShader,fragmentShader:ka.fragmentShader}),this._uniformsBlend=Vi.clone(Uh.uniforms),this._uniformsBlend.tDiffuse.value=this._weightsRT.texture,this._materialBlend=new at({uniforms:this._uniformsBlend,vertexShader:Uh.vertexShader,fragmentShader:Uh.fragmentShader}),this._fsQuad=new Qn(null)}render(e,t,n){this._uniformsEdges.tDiffuse.value=n.texture,this._fsQuad.material=this._materialEdges,e.setRenderTarget(this._edgesRT),this.clear&&e.clear(),this._fsQuad.render(e),this._fsQuad.material=this._materialWeights,e.setRenderTarget(this._weightsRT),this.clear&&e.clear(),this._fsQuad.render(e),this._uniformsBlend.tColor.value=n.texture,this._fsQuad.material=this._materialBlend,this.renderToScreen?(e.setRenderTarget(null),this._fsQuad.render(e)):(e.setRenderTarget(t),this.clear&&e.clear(),this._fsQuad.render(e))}setSize(e,t){this._edgesRT.setSize(e,t),this._weightsRT.setSize(e,t),this._materialEdges.uniforms.resolution.value.set(1/e,1/t),this._materialWeights.uniforms.resolution.value.set(1/e,1/t),this._materialBlend.uniforms.resolution.value.set(1/e,1/t)}dispose(){this._edgesRT.dispose(),this._weightsRT.dispose(),this._areaTexture.dispose(),this._searchTexture.dispose(),this._materialEdges.dispose(),this._materialWeights.dispose(),this._materialBlend.dispose(),this._fsQuad.dispose()}_getAreaTexture(){return"data:image/png;base64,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"}_getSearchTexture(){return"data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAEIAAAAhCAAAAABIXyLAAAAAOElEQVRIx2NgGAWjYBSMglEwEICREYRgFBZBqDCSLA2MGPUIVQETE9iNUAqLR5gIeoQKRgwXjwAAGn4AtaFeYLEAAAAASUVORK5CYII="}};var r1=12,dg=8e3,Ga=()=>{let i=globalThis.scheduler;return typeof i?.yield=="function"?i.yield():new Promise(e=>setTimeout(e,0))},ws=(i,e,t,n,r,s)=>{let o=s?{traverse:l=>t.traverse(c=>{s(c)&&l(c)}),traverseVisible:()=>{}}:t,a=i.getRenderTarget();i.setRenderTarget(e);try{i.compile(o,n,r)}finally{i.setRenderTarget(a)}},pg=i=>i.info.programs??[],fg=new WeakSet,pf=i=>{if(i.debug.checkShaderErrors)return;let e=i.getContext();pg(i).forEach(t=>{if(fg.has(t)||!t.isReady()||(fg.add(t),e.getProgramParameter(t.program,e.LINK_STATUS)))return;let n=(e.getAttachedShaders(t.program)??[]).filter(r=>!e.getShaderParameter(r,e.COMPILE_STATUS)).map(r=>e.getShaderInfoLog(r));console.error(`[Machi] shader program ${t.name||t.type} failed to link`,{link:e.getProgramInfoLog(t.program),shaders:n})})},mg=(i,e)=>new Promise((t,n)=>{let r=performance.now(),s=()=>{if(e?.aborted){n(new DOMException("Aborted","AbortError"));return}if(pg(i).every(o=>o.isReady())){t();return}if(performance.now()-r>dg){console.warn(`[Machi] shader programs still compiling after ${dg} ms, drawing anyway`),t();return}setTimeout(s,r1)};s()});var gg={name:"LuminosityHighPassShader",uniforms:{tDiffuse:{value:null},luminosityThreshold:{value:1},smoothWidth:{value:1},defaultColor:{value:new re(0)},defaultOpacity:{value:0}},vertexShader:`

		varying vec2 vUv;

		void main() {

			vUv = uv;

			gl_Position = projectionMatrix * modelViewMatrix * vec4( position, 1.0 );

		}`,fragmentShader:`

		uniform sampler2D tDiffuse;
		uniform vec3 defaultColor;
		uniform float defaultOpacity;
		uniform float luminosityThreshold;
		uniform float smoothWidth;

		varying vec2 vUv;

		void main() {

			vec4 texel = texture2D( tDiffuse, vUv );

			float v = luminance( texel.xyz );

			vec4 outputColor = vec4( defaultColor.rgb, defaultOpacity );

			float alpha = smoothstep( luminosityThreshold, luminosityThreshold + smoothWidth, v );

			gl_FragColor = mix( outputColor, texel, alpha );

		}`};var wo=class i extends Vn{constructor(e,t=1,n,r){super(),this.strength=t,this.radius=n,this.threshold=r,this.resolution=e!==void 0?new Y(e.x,e.y):new Y(256,256),this.clearColor=new re(0,0,0),this.needsSwap=!1,this.renderTargetsHorizontal=[],this.renderTargetsVertical=[],this.nMips=5;let s=Math.round(this.resolution.x/2),o=Math.round(this.resolution.y/2);this.renderTargetBright=new Nt(s,o,{type:Kt}),this.renderTargetBright.texture.name="UnrealBloomPass.bright",this.renderTargetBright.texture.generateMipmaps=!1;for(let h=0;h<this.nMips;h++){let d=new Nt(s,o,{type:Kt});d.texture.name="UnrealBloomPass.h"+h,d.texture.generateMipmaps=!1,this.renderTargetsHorizontal.push(d);let u=new Nt(s,o,{type:Kt});u.texture.name="UnrealBloomPass.v"+h,u.texture.generateMipmaps=!1,this.renderTargetsVertical.push(u),s=Math.round(s/2),o=Math.round(o/2)}let a=gg;this.highPassUniforms=Vi.clone(a.uniforms),this.highPassUniforms.luminosityThreshold.value=r,this.highPassUniforms.smoothWidth.value=.01,this.materialHighPassFilter=new at({uniforms:this.highPassUniforms,vertexShader:a.vertexShader,fragmentShader:a.fragmentShader}),this.separableBlurMaterials=[];let l=[6,10,14,18,22];s=Math.round(this.resolution.x/2),o=Math.round(this.resolution.y/2);for(let h=0;h<this.nMips;h++)this.separableBlurMaterials.push(this._getSeparableBlurMaterial(l[h])),this.separableBlurMaterials[h].uniforms.invSize.value=new Y(1/s,1/o),s=Math.round(s/2),o=Math.round(o/2);this.compositeMaterial=this._getCompositeMaterial(this.nMips),this.compositeMaterial.uniforms.blurTexture1.value=this.renderTargetsVertical[0].texture,this.compositeMaterial.uniforms.blurTexture2.value=this.renderTargetsVertical[1].texture,this.compositeMaterial.uniforms.blurTexture3.value=this.renderTargetsVertical[2].texture,this.compositeMaterial.uniforms.blurTexture4.value=this.renderTargetsVertical[3].texture,this.compositeMaterial.uniforms.blurTexture5.value=this.renderTargetsVertical[4].texture,this.compositeMaterial.uniforms.bloomStrength.value=t,this.compositeMaterial.uniforms.bloomRadius.value=.1;let c=[1,.8,.6,.4,.2];this.compositeMaterial.uniforms.bloomFactors.value=c,this.bloomTintColors=[new _(1,1,1),new _(1,1,1),new _(1,1,1),new _(1,1,1),new _(1,1,1)],this.compositeMaterial.uniforms.bloomTintColors.value=this.bloomTintColors,this.copyUniforms=Vi.clone(_o.uniforms),this.blendMaterial=new at({uniforms:this.copyUniforms,vertexShader:_o.vertexShader,fragmentShader:_o.fragmentShader,premultipliedAlpha:!0,blending:$t,depthTest:!1,depthWrite:!1,transparent:!0}),this._oldClearColor=new re,this._oldClearAlpha=1,this._basic=new Ct,this._fsQuad=new Qn(null)}dispose(){for(let e=0;e<this.renderTargetsHorizontal.length;e++)this.renderTargetsHorizontal[e].dispose();for(let e=0;e<this.renderTargetsVertical.length;e++)this.renderTargetsVertical[e].dispose();this.renderTargetBright.dispose();for(let e=0;e<this.separableBlurMaterials.length;e++)this.separableBlurMaterials[e].dispose();this.compositeMaterial.dispose(),this.blendMaterial.dispose(),this._basic.dispose(),this._fsQuad.dispose()}setSize(e,t){let n=Math.round(e/2),r=Math.round(t/2);this.renderTargetBright.setSize(n,r);for(let s=0;s<this.nMips;s++)this.renderTargetsHorizontal[s].setSize(n,r),this.renderTargetsVertical[s].setSize(n,r),this.separableBlurMaterials[s].uniforms.invSize.value=new Y(1/n,1/r),n=Math.round(n/2),r=Math.round(r/2)}render(e,t,n,r,s){e.getClearColor(this._oldClearColor),this._oldClearAlpha=e.getClearAlpha();let o=e.autoClear;e.autoClear=!1,e.setClearColor(this.clearColor,0),s&&e.state.buffers.stencil.setTest(!1),this.renderToScreen&&(this._fsQuad.material=this._basic,this._basic.map=n.texture,e.setRenderTarget(null),e.clear(),this._fsQuad.render(e)),this.highPassUniforms.tDiffuse.value=n.texture,this.highPassUniforms.luminosityThreshold.value=this.threshold,this._fsQuad.material=this.materialHighPassFilter,e.setRenderTarget(this.renderTargetBright),e.clear(),this._fsQuad.render(e);let a=this.renderTargetBright;for(let l=0;l<this.nMips;l++)this._fsQuad.material=this.separableBlurMaterials[l],this.separableBlurMaterials[l].uniforms.colorTexture.value=a.texture,this.separableBlurMaterials[l].uniforms.direction.value=i.BlurDirectionX,e.setRenderTarget(this.renderTargetsHorizontal[l]),e.clear(),this._fsQuad.render(e),this.separableBlurMaterials[l].uniforms.colorTexture.value=this.renderTargetsHorizontal[l].texture,this.separableBlurMaterials[l].uniforms.direction.value=i.BlurDirectionY,e.setRenderTarget(this.renderTargetsVertical[l]),e.clear(),this._fsQuad.render(e),a=this.renderTargetsVertical[l];this._fsQuad.material=this.compositeMaterial,this.compositeMaterial.uniforms.bloomStrength.value=this.strength,this.compositeMaterial.uniforms.bloomRadius.value=this.radius,this.compositeMaterial.uniforms.bloomTintColors.value=this.bloomTintColors,e.setRenderTarget(this.renderTargetsHorizontal[0]),e.clear(),this._fsQuad.render(e),this._fsQuad.material=this.blendMaterial,this.copyUniforms.tDiffuse.value=this.renderTargetsHorizontal[0].texture,s&&e.state.buffers.stencil.setTest(!0),this.renderToScreen?(e.setRenderTarget(null),this._fsQuad.render(e)):(e.setRenderTarget(n),this._fsQuad.render(e)),e.setClearColor(this._oldClearColor,this._oldClearAlpha),e.autoClear=o}_getSeparableBlurMaterial(e){let t=[],n=e/3;for(let r=0;r<e;r++)t.push(.39894*Math.exp(-.5*r*r/(n*n))/n);return new at({defines:{KERNEL_RADIUS:e},uniforms:{colorTexture:{value:null},invSize:{value:new Y(.5,.5)},direction:{value:new Y(.5,.5)},gaussianCoefficients:{value:t}},vertexShader:`

				varying vec2 vUv;

				void main() {

					vUv = uv;
					gl_Position = projectionMatrix * modelViewMatrix * vec4( position, 1.0 );

				}`,fragmentShader:`

				#include <common>

				varying vec2 vUv;

				uniform sampler2D colorTexture;
				uniform vec2 invSize;
				uniform vec2 direction;
				uniform float gaussianCoefficients[KERNEL_RADIUS];

				void main() {

					float weightSum = gaussianCoefficients[0];
					vec3 diffuseSum = texture2D( colorTexture, vUv ).rgb * weightSum;

					for ( int i = 1; i < KERNEL_RADIUS; i ++ ) {

						float x = float( i );
						float w = gaussianCoefficients[i];
						vec2 uvOffset = direction * invSize * x;
						vec3 sample1 = texture2D( colorTexture, vUv + uvOffset ).rgb;
						vec3 sample2 = texture2D( colorTexture, vUv - uvOffset ).rgb;
						diffuseSum += ( sample1 + sample2 ) * w;

					}

					gl_FragColor = vec4( diffuseSum, 1.0 );

				}`})}_getCompositeMaterial(e){return new at({defines:{NUM_MIPS:e},uniforms:{blurTexture1:{value:null},blurTexture2:{value:null},blurTexture3:{value:null},blurTexture4:{value:null},blurTexture5:{value:null},bloomStrength:{value:1},bloomFactors:{value:null},bloomTintColors:{value:null},bloomRadius:{value:0}},vertexShader:`

				varying vec2 vUv;

				void main() {

					vUv = uv;
					gl_Position = projectionMatrix * modelViewMatrix * vec4( position, 1.0 );

				}`,fragmentShader:`

				varying vec2 vUv;

				uniform sampler2D blurTexture1;
				uniform sampler2D blurTexture2;
				uniform sampler2D blurTexture3;
				uniform sampler2D blurTexture4;
				uniform sampler2D blurTexture5;
				uniform float bloomStrength;
				uniform float bloomRadius;
				uniform float bloomFactors[NUM_MIPS];
				uniform vec3 bloomTintColors[NUM_MIPS];

				float lerpBloomFactor( const in float factor ) {

					float mirrorFactor = 1.2 - factor;
					return mix( factor, mirrorFactor, bloomRadius );

				}

				void main() {

					// 3.0 for backwards compatibility with previous alpha-based intensity
					vec3 bloom = 3.0 * bloomStrength * (
						lerpBloomFactor( bloomFactors[ 0 ] ) * bloomTintColors[ 0 ] * texture2D( blurTexture1, vUv ).rgb +
						lerpBloomFactor( bloomFactors[ 1 ] ) * bloomTintColors[ 1 ] * texture2D( blurTexture2, vUv ).rgb +
						lerpBloomFactor( bloomFactors[ 2 ] ) * bloomTintColors[ 2 ] * texture2D( blurTexture3, vUv ).rgb +
						lerpBloomFactor( bloomFactors[ 3 ] ) * bloomTintColors[ 3 ] * texture2D( blurTexture4, vUv ).rgb +
						lerpBloomFactor( bloomFactors[ 4 ] ) * bloomTintColors[ 4 ] * texture2D( blurTexture5, vUv ).rgb
					);

					float bloomAlpha = max( bloom.r, max( bloom.g, bloom.b ) );
					gl_FragColor = vec4( bloom, bloomAlpha );

				}`})}};wo.BlurDirectionX=new Y(1,0);wo.BlurDirectionY=new Y(0,1);var s1=`
varying vec2 vUv;
void main() {
    vUv = uv;
    gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0);
}
`,o1=`
float pHash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float pNoise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    vec2 u = f * f * (3.0 - 2.0 * f);
    return mix(mix(pHash(i), pHash(i + vec2(1.0, 0.0)), u.x), mix(pHash(i + vec2(0.0, 1.0)), pHash(i + vec2(1.0, 1.0)), u.x), u.y);
}
float pFbm(vec2 p) {
    float value = 0.0;
    float amplitude = 0.5;
    for (int i = 0; i < 4; i++) {
        value += amplitude * pNoise(p);
        p = p * 2.03 + vec2(17.1, 9.2);
        amplitude *= 0.5;
    }
    return value;
}
`,Gh=`
uniform sampler2D tBloom;
uniform sampler2D tStreak;
uniform vec3 uStreakTint;
uniform float uStreakStrength;
vec3 machiBloomed(vec2 uv) { return texture2D(tDiffuse, uv).rgb + texture2D(tBloom, uv).rgb; }
vec3 machiGlowed(vec2 uv) { return machiBloomed(uv) + texture2D(tStreak, uv).rgb * uStreakTint * uStreakStrength; }
`,xg=()=>({tBloom:{value:null},tStreak:{value:null},uStreakTint:{value:new re(.62,.74,1)},uStreakStrength:{value:0}}),Li=i=>new at({vertexShader:s1,depthTest:!1,depthWrite:!1,...i}),a1=`
uniform sampler2D tDiffuse;
uniform sampler2D tDepth;
uniform vec2 uTexel;
uniform float uInkScale;
uniform float uDepthRange;
uniform float uThreshold;
uniform vec3 uInk;
uniform float uInkStrength;
uniform mat4 uProjInv;
uniform mat4 uCamWorld;
uniform float uTime;
uniform vec3 uMistColor;
uniform float uMistAmount;
uniform float uMistHeight;
uniform vec2 uWind;
uniform vec4 uGlowA;
uniform vec3 uGlowColorA;
uniform vec4 uGlowB;
uniform vec3 uGlowColorB;
uniform vec3 uCloudColor;
uniform float uCloudAmount;
uniform float uHaze;
uniform vec2 uHazeRange;
uniform float uLightning;
uniform vec3 uLightningColor;
uniform float uAspect;
varying vec2 vUv;
${o1}
float depthAt(vec2 uv) { return texture2D(tDepth, uv).x * uDepthRange; }
void main() {
    vec4 color = texture2D(tDiffuse, vUv);
    float raw = texture2D(tDepth, vUv).x;
    float d = raw * uDepthRange;
    bool sky = raw > 0.9999;
    // \u58A8\u7EBF\uFF1A\u5E73\u9762\u4E0A\u6DF1\u5EA6\u7684\u4E8C\u9636\u5DEE\u5206\u4E3A\u96F6\uFF0C\u53EA\u6709\u8F6E\u5ED3\u548C\u6298\u89D2\u4E0D\u4E3A\u96F6\u3002\u53D6\u6837\u6B65\u957F\u6309\u5C4F\u5E55\u50CF\u7D20\uFF08\u8D85\u91C7\u6837\u65F6 uInkScale > 1\uFF09\uFF0C\u7EBF\u5BBD\u4E0D\u968F\u8D85\u91C7\u6837\u53D8\u3002
    vec2 inkStep = uTexel * uInkScale;
    float l = depthAt(vUv - vec2(inkStep.x, 0.0));
    float r = depthAt(vUv + vec2(inkStep.x, 0.0));
    float u = depthAt(vUv + vec2(0.0, inkStep.y));
    float b = depthAt(vUv - vec2(0.0, inkStep.y));
    float lu = depthAt(vUv + vec2(-inkStep.x, inkStep.y));
    float rb = depthAt(vUv + vec2(inkStep.x, -inkStep.y));
    float ru = depthAt(vUv + inkStep);
    float lb = depthAt(vUv - inkStep);
    float laplace = abs(l + r - 2.0 * d) + abs(u + b - 2.0 * d) + 0.5 * (abs(lu + rb - 2.0 * d) + abs(ru + lb - 2.0 * d));
    float line = smoothstep(uThreshold, uThreshold * 2.6, laplace) * (sky ? 0.0 : 1.0);
    vec3 rgb = mix(color.rgb, uInk, line * uInkStrength);

    if (sky) {
#ifndef MACHI_CUTOUT
        // \u5929\u7A7A\uFF1A\u4E24\u5C42\u6162\u6162\u6F02\u7684\u4E91\uFF0C\u95EA\u7535\u65F6\u4ECE\u4E91\u91CC\u4EAE\u8D77\u6765\u3002
        vec2 p = vec2(vUv.x * uAspect, vUv.y) * 2.4 + vec2(uTime * 0.012, 0.0);
        float cloud = smoothstep(mix(0.62, 0.38, uCloudAmount), 0.85, pFbm(p)) * smoothstep(0.0, 0.55, vUv.y) * (0.35 + 0.65 * uCloudAmount);
        float wisp = smoothstep(0.55, 0.9, pFbm(p * 2.3 + vec2(uTime * 0.02, 3.1))) * (0.5 + 0.5 * uCloudAmount);
        rgb += uCloudColor * (cloud * 0.55 + wisp * 0.18);
        rgb += uLightningColor * uLightning * (0.18 + 1.1 * cloud + 0.4 * wisp);
        rgb = mix(rgb, uMistColor, uHaze * 0.7);
#endif
    } else {
        // \u8FD8\u539F\u4E16\u754C\u5750\u6807\uFF0C\u753B\u8D34\u5730\u7684\u96FE\u3002
        vec4 ndc = vec4(vUv * 2.0 - 1.0, raw * 2.0 - 1.0, 1.0);
        vec4 view = uProjInv * ndc;
        view /= view.w;
        vec3 world = (uCamWorld * view).xyz;
        float height = max(world.y, 0.0);
        float drift = pFbm(world.xz * 0.32 + uWind * uTime) * 0.65 + pFbm(world.xz * 0.9 - uWind * uTime * 1.7) * 0.35;
        float density = uMistAmount * exp(-height / uMistHeight) * (0.35 + 0.9 * drift);
        // \u706F\u5728\u96FE\u91CC\u6563\u5F00\uFF1A\u79BB\u5E97\u95E8\u3001\u8DEF\u706F\u8D8A\u8FD1\uFF0C\u96FE\u8D8A\u4EAE\u8D8A\u6696\u3002
        vec2 da = world.xz - uGlowA.xz;
        vec2 db = world.xz - uGlowB.xz;
        vec3 lit = uMistColor
            + uGlowColorA * exp(-dot(da, da) / (uGlowA.w * uGlowA.w)) * exp(-height / 2.2)
            + uGlowColorB * exp(-dot(db, db) / (uGlowB.w * uGlowB.w)) * exp(-height / 3.0);
        rgb = mix(rgb, lit, clamp(density, 0.0, 0.85));
        // \u96FE\u5929\uFF1A\u79BB\u955C\u5934\u8D8A\u8FDC\u8D8A\u7070\u3002
        rgb = mix(rgb, uMistColor, uHaze * (0.3 + 0.7 * smoothstep(uHazeRange.x, uHazeRange.y, d)));
        rgb += rgb * uLightning * 0.18;
    }
    gl_FragColor = vec4(rgb, color.a);
}
`,zh=class extends Vn{constructor(t,n=!1){super();this.scene=t;this.needsSwap=!1,this.material=Li({uniforms:{tDiffuse:{value:null},tDepth:{value:null},uTexel:{value:new Y},uInkScale:{value:1},uDepthRange:{value:100},uThreshold:{value:.05},uInk:{value:new re(724762)},uInkStrength:{value:.82},uProjInv:{value:new Ve},uCamWorld:{value:new Ve},uTime:{value:0},uMistColor:{value:new re},uMistAmount:{value:.22},uMistHeight:{value:.55},uWind:{value:new Y(.05,.02)},uGlowA:{value:new qe(0,0,0,2.4)},uGlowColorA:{value:new re},uGlowB:{value:new qe(0,0,0,1.8)},uGlowColorB:{value:new re},uCloudColor:{value:new re},uCloudAmount:{value:1},uHaze:{value:0},uHazeRange:{value:new Y(50,70)},uLightning:{value:0},uLightningColor:{value:new re(13228287)},uAspect:{value:16/9}},fragmentShader:a1,defines:n?{MACHI_CUTOUT:""}:{}}),this.quad=new Qn(this.material)}scene;material;quad;setSize(t,n){this.material.uniforms.uTexel.value.set(1/Math.max(1,t),1/Math.max(1,n)),this.material.uniforms.uAspect.value=t/Math.max(1,n)}render(t){this.material.uniforms.tDiffuse.value=this.scene.target.texture,this.material.uniforms.tDepth.value=this.scene.target.depthTexture,t.setRenderTarget(this.scene.lit),this.quad.render(t)}dispose(){this.material.dispose(),this.quad.dispose()}},l1=`
uniform sampler2D tDiffuse;
uniform vec2 uTexel;
uniform float uThreshold;
varying vec2 vUv;
${Gh}
void main() {
    vec3 c = machiBloomed(vUv + uTexel * vec2(-1.0, -1.0))
        + machiBloomed(vUv + uTexel * vec2(1.0, -1.0))
        + machiBloomed(vUv + uTexel * vec2(-1.0, 1.0))
        + machiBloomed(vUv + uTexel * vec2(1.0, 1.0));
    c *= 0.25;
    float luminance = dot(c, vec3(0.2126, 0.7152, 0.0722));
    gl_FragColor = vec4(c * smoothstep(uThreshold, uThreshold + 0.5, luminance), 1.0);
}
`,c1=`
uniform sampler2D tDiffuse;
uniform vec2 uStep;
varying vec2 vUv;
void main() {
    vec3 sum = texture2D(tDiffuse, vUv).rgb * 0.2;
    float weights[4];
    weights[0] = 0.17; weights[1] = 0.13; weights[2] = 0.08; weights[3] = 0.04;
    for (int i = 0; i < 4; i++) {
        vec2 offset = uStep * float(i + 1);
        sum += (texture2D(tDiffuse, vUv + offset).rgb + texture2D(tDiffuse, vUv - offset).rgb) * weights[i];
    }
    gl_FragColor = vec4(sum, 1.0);
}
`,jr=()=>new Nt(1,1,{type:Kt,depthBuffer:!1}),kh=class extends Vn{constructor(t,n){super();this.scene=t;this.needsSwap=!1,this.bright=Li({uniforms:{...n,tDiffuse:{value:null},uTexel:{value:new Y},uThreshold:{value:1.1}},fragmentShader:l1}),this.blur=Li({uniforms:{tDiffuse:{value:null},uStep:{value:new Y}},fragmentShader:c1}),this.texture=this.targets[1].texture}scene;targets=[jr(),jr()];bright;blur;quad=new Qn;width=1;texture;setSize(t,n){this.width=Math.max(1,Math.round(t/4));let r=Math.max(1,Math.round(n/4));this.targets.forEach(s=>s.setSize(this.width,r)),this.bright.uniforms.uTexel.value.set(1/Math.max(1,t),1/Math.max(1,n))}render(t){let[n,r]=this.targets;this.bright.uniforms.tDiffuse.value=this.scene.lit.texture,this.quad.material=this.bright,t.setRenderTarget(n),this.quad.render(t);let s=n,o=r;[1,4,14].forEach(a=>{this.blur.uniforms.tDiffuse.value=s.texture,this.blur.uniforms.uStep.value.set(a/this.width,0),this.quad.material=this.blur,t.setRenderTarget(o),this.quad.render(t),[s,o]=[o,s]})}dispose(){this.targets.forEach(t=>t.dispose()),this.bright.dispose(),this.blur.dispose(),this.quad.dispose()}};var h1=[6,10,14,18,22],u1=new Y(1,0),d1=new Y(0,1),f1=i=>{let e=i/3;return Array.from({length:i},(t,n)=>.39894*Math.exp(-.5*n*n/(e*e))/e)},p1=(i,e)=>{let t=f1(i),n=[],r=[];for(let s=1;s<i;s+=e?2:1){let o=t[s],a=e&&s+1<i?t[s+1]:0;n.push(s+a/(o+a)),r.push(o+a)}return{center:t[0],offsets:n,weights:r}},m1=i=>`
uniform sampler2D colorTexture;
uniform vec2 invSize;
uniform vec2 direction;
uniform float uCenter;
uniform float uOffsets[${i}];
uniform float uWeights[${i}];
varying vec2 vUv;
void main() {
    vec3 sum = texture2D(colorTexture, vUv).rgb * uCenter;
    for (int i = 0; i < ${i}; i++) {
        vec2 offset = direction * invSize * uOffsets[i];
        sum += (texture2D(colorTexture, vUv + offset).rgb + texture2D(colorTexture, vUv - offset).rgb) * uWeights[i];
    }
    gl_FragColor = vec4(sum, 1.0);
}
`,vg=(i,e)=>{let{center:t,offsets:n,weights:r}=p1(i,e);return Li({uniforms:{colorTexture:{value:null},invSize:{value:new Y},direction:{value:new Y},uCenter:{value:t},uOffsets:{value:n},uWeights:{value:r}},fragmentShader:m1(n.length)})},g1=`
#include <common>
uniform sampler2D tDiffuse;
uniform float luminosityThreshold;
uniform float smoothWidth;
uniform vec2 uSpread;
varying vec2 vUv;
vec3 bright(vec2 uv) {
    vec3 texel = texture2D(tDiffuse, uv).rgb;
    return texel * smoothstep(luminosityThreshold, luminosityThreshold + smoothWidth, luminance(texel));
}
void main() {
#ifdef MACHI_SPREAD
    vec3 c = (bright(vUv - uSpread) + bright(vUv + vec2(uSpread.x, -uSpread.y))
        + bright(vUv + vec2(-uSpread.x, uSpread.y)) + bright(vUv + uSpread)) * 0.25;
#else
    vec3 c = bright(vUv);
#endif
    gl_FragColor = vec4(c, 1.0);
}
`,Vh=class extends wo{constructor(t,n,r,s,o){super(new Y(2,2),r,s,o);this.scene=t;this.scale=n;this.separableBlurMaterials.forEach(l=>l.dispose()),this.separableBlurMaterials=[];let a=h1.slice(0,this.nMips).map(l=>Math.max(2,Math.round(l*2/n)));this.blurX=a.map((l,c)=>vg(l,c===0)),this.blurY=a.map(l=>vg(l,!0)),this.highPass=Li({uniforms:{tDiffuse:{value:null},luminosityThreshold:{value:o},smoothWidth:{value:.01},uSpread:{value:new Y}},fragmentShader:g1,defines:n>2?{MACHI_SPREAD:""}:{}}),this.materialHighPassFilter.dispose(),this.materialHighPassFilter=this.highPass}scene;scale;quad=new Qn;oldClearColor=new re;highPass;blurX;blurY;get texture(){return this.renderTargetsHorizontal[0].texture}setSize(t,n){let r=Math.max(1,Math.round(t/this.scale)),s=Math.max(1,Math.round(n/this.scale));this.renderTargetBright.setSize(r,s),this.highPass.uniforms.uSpread.value.set(this.scale/4/Math.max(1,t),this.scale/4/Math.max(1,n));for(let o=0;o<this.nMips;o+=1)this.renderTargetsHorizontal[o].setSize(r,s),this.renderTargetsVertical[o].setSize(r,s),this.blurX[o].uniforms.invSize.value.set(1/r,1/s),this.blurY[o].uniforms.invSize.value.set(1/r,1/s),r=Math.max(1,Math.round(r/2)),s=Math.max(1,Math.round(s/2))}render(t){t.getClearColor(this.oldClearColor);let n=t.getClearAlpha(),r=t.autoClear;t.autoClear=!1,t.setClearColor(this.clearColor,0);let s=(l,c)=>{this.quad.material=l,t.setRenderTarget(c),t.clear(),this.quad.render(t)};this.highPass.uniforms.tDiffuse.value=this.scene.lit.texture,this.highPass.uniforms.luminosityThreshold.value=this.threshold,s(this.highPass,this.renderTargetBright);let o=this.renderTargetBright;for(let l=0;l<this.nMips;l+=1){let c=this.blurX[l],h=this.blurY[l];c.uniforms.colorTexture.value=o.texture,c.uniforms.direction.value=u1,s(c,this.renderTargetsHorizontal[l]),h.uniforms.colorTexture.value=this.renderTargetsHorizontal[l].texture,h.uniforms.direction.value=d1,s(h,this.renderTargetsVertical[l]),o=this.renderTargetsVertical[l]}let a=this.compositeMaterial.uniforms;a.bloomStrength.value=this.strength,a.bloomRadius.value=this.radius,a.bloomTintColors.value=this.bloomTintColors,s(this.compositeMaterial,this.renderTargetsHorizontal[0]),t.setClearColor(this.oldClearColor,n),t.autoClear=r}dispose(){super.dispose(),this.highPass.dispose(),[...this.blurX,...this.blurY].forEach(t=>t.dispose()),this.quad.dispose()}};var x1=8,bg=5,Mg=48,Sg=`
uniform float uDepthRange;
uniform float uFocus;
uniform float uFocusBand;
uniform float uFocusFalloff;
uniform float uCocRadius;
uniform float uTiltRadius;
// \u79BB\u7126\u5706\u7684\u534A\u5F84\uFF08\u5168\u5206\u8FA8\u7387\u50CF\u7D20\uFF09\uFF1A\u5BF9\u7126\u9762\u4E4B\u524D\u4E3A\u8D1F\u3001\u4E4B\u540E\u4E3A\u6B63\uFF1B\u79FB\u8F74\u6309\u753B\u9762\u4E0A\u4E0B\u53E6\u7B97\uFF0C\u5F53\u6210\u540E\u666F\u3002
float machiCoc(float depth01, vec2 uv) {
    float offset = depth01 * uDepthRange - uFocus;
    float coc = smoothstep(uFocusBand, uFocusBand + uFocusFalloff, abs(offset)) * uCocRadius * (offset < 0.0 ? -1.0 : 1.0);
    float tilt = smoothstep(0.2, 0.55, abs(uv.y - 0.5)) * uTiltRadius;
    return abs(coc) >= tilt ? coc : tilt;
}
`,v1=`
uniform sampler2D tDiffuse;
uniform sampler2D tDepth;
uniform vec2 uSourceTexel;
varying vec2 vUv;
${Sg}
${Gh}
float widest(float a, float b) { return abs(a) >= abs(b) ? a : b; }
void main() {
    vec2 o = uSourceTexel * 0.5;
    vec2 p0 = vUv + vec2(-o.x, -o.y);
    vec2 p1 = vUv + vec2(o.x, -o.y);
    vec2 p2 = vUv + vec2(-o.x, o.y);
    vec2 p3 = vUv + vec2(o.x, o.y);
#ifdef MACHI_CUTOUT
    float d0 = texture2D(tDepth, p0).x;
    float d1 = texture2D(tDepth, p1).x;
    float d2 = texture2D(tDepth, p2).x;
    float d3 = texture2D(tDepth, p3).x;
    float h0 = step(d0, 0.9999);
    float h1 = step(d1, 0.9999);
    float h2 = step(d2, 0.9999);
    float h3 = step(d3, 0.9999);
    float hits = h0 + h1 + h2 + h3;
    vec3 color = hits > 0.0
        ? (machiGlowed(p0) * h0 + machiGlowed(p1) * h1 + machiGlowed(p2) * h2 + machiGlowed(p3) * h3) / hits
        : (machiGlowed(p0) + machiGlowed(p1) + machiGlowed(p2) + machiGlowed(p3)) * 0.25;
    float coc = widest(
        widest(machiCoc(d0, p0) * h0, machiCoc(d1, p1) * h1),
        widest(machiCoc(d2, p2) * h2, machiCoc(d3, p3) * h3)
    );
#else
    vec3 color = (machiGlowed(p0) + machiGlowed(p1) + machiGlowed(p2) + machiGlowed(p3)) * 0.25;
    float coc = widest(
        widest(machiCoc(texture2D(tDepth, p0).x, p0), machiCoc(texture2D(tDepth, p1).x, p1)),
        widest(machiCoc(texture2D(tDepth, p2).x, p2), machiCoc(texture2D(tDepth, p3).x, p3))
    );
#endif
    gl_FragColor = vec4(color, coc);
}
`,y1=`
uniform sampler2D tSource;
uniform vec2 uSourceTexel;
varying vec2 vUv;
float widest(float a, float b) { return abs(a) >= abs(b) ? a : b; }
void main() {
    vec2 o = uSourceTexel * 0.5;
    vec4 s0 = texture2D(tSource, vUv + vec2(-o.x, -o.y));
    vec4 s1 = texture2D(tSource, vUv + vec2(o.x, -o.y));
    vec4 s2 = texture2D(tSource, vUv + vec2(-o.x, o.y));
    vec4 s3 = texture2D(tSource, vUv + vec2(o.x, o.y));
    gl_FragColor = vec4((s0.rgb + s1.rgb + s2.rgb + s3.rgb) * 0.25, widest(widest(s0.a, s1.a), widest(s2.a, s3.a)));
}
`,b1=`
uniform sampler2D tSource;
uniform vec2 uTexel;
uniform float uMaxCoc;
uniform float uLevelScale;
uniform float uTaps;
varying vec2 vUv;
// \u6BCF\u4E2A\u53D6\u6837\u70B9\u6BD4\u4E0A\u4E00\u4E2A\u591A\u8F6C\u4E00\u4E2A\u9EC4\u91D1\u89D2\uFF1A\u65B9\u5411\u7528\u8F6C\u4E00\u4E2A\u9EC4\u91D1\u89D2\u7684\u77E9\u9635\u4E00\u8DEF\u4E58\u4E0B\u53BB\uFF0C\u4E0D\u7528\u6BCF\u4E2A\u70B9\u7B97\u4E00\u6B21 cos\u3001sin\u3002
const mat2 GOLDEN_TURN = mat2(-0.73736888, 0.67549029, -0.67549029, -0.73736888);
const float MARGIN = 1.2;
void main() {
    vec4 center = texture2D(tSource, vUv);
    float centerCoc = center.a / uLevelScale;
    vec4 far = vec4(0.0);
    vec4 near = vec4(0.0);
    vec2 direction = vec2(1.0, 0.0);
    for (int i = 0; i < ${Mg}; i++) {
        if (float(i) >= uTaps) break;
        float radius = sqrt((float(i) + 0.5) / uTaps) * uMaxCoc;
        vec4 tap = texture2D(tSource, vUv + direction * radius * uTexel);
        direction = GOLDEN_TURN * direction;
        float tapCoc = tap.a / uLevelScale;
        // \u540E\u666F\uFF1A\u53D6\u6837\u70B9\u7684\u5706\u4E0E\u4E2D\u5FC3\u7684\u5706\u91CC\u5C0F\u7684\u90A3\u4E2A\u76D6\u5F97\u5230\u8FD9\u91CC\u624D\u6536\uFF08\u6E05\u695A\u7684\u524D\u666F\u4E0D\u88AB\u8EAB\u540E\u7684\u865A\u666F\u7CCA\u4E0A\uFF09\u3002
        float farCoc = max(min(centerCoc, tapCoc), 0.0);
        float farWeight = clamp((farCoc - radius + MARGIN) / MARGIN, 0.0, 1.0);
        // \u524D\u666F\uFF1A\u81EA\u5DF1\u7684\u5706\u76D6\u5F97\u5230\u8FD9\u91CC\u5C31\u6536\uFF1B\u6E05\u695A\u7684\u70B9\u4E0D\u7B97\u524D\u666F\u3002
        float nearWeight = clamp((-tapCoc - radius + MARGIN) / MARGIN, 0.0, 1.0) * step(1.0, -tapCoc);
        far += vec4(tap.rgb, 1.0) * farWeight;
        near += vec4(tap.rgb, 1.0) * nearWeight;
    }
    vec3 farColor = far.a > 0.0 ? far.rgb / far.a : center.rgb;
    vec3 nearColor = near.a > 0.0 ? near.rgb / near.a : center.rgb;
    // \u524D\u666F\u76D6\u4F4F\u7684\u6BD4\u4F8B\uFF1A\u5706\u76D8\u7EA6\u4E09\u5206\u4E4B\u4E00\u7684\u6837\u662F\u524D\u666F\u65F6\u5C31\u7B97\u5168\u76D6\u4F4F\u3002
    float nearAlpha = clamp(near.a * 3.14159 / uTaps, 0.0, 1.0);
    gl_FragColor = vec4(mix(farColor, nearColor, nearAlpha), nearAlpha);
}
`,M1=`
uniform sampler2D tSource;
uniform vec2 uTexel;
varying vec2 vUv;
void main() {
    vec2 o = uTexel * 0.5;
    gl_FragColor = (texture2D(tSource, vUv + vec2(-o.x, -o.y)) + texture2D(tSource, vUv + vec2(o.x, -o.y))
        + texture2D(tSource, vUv + vec2(-o.x, o.y)) + texture2D(tSource, vUv + vec2(o.x, o.y))) * 0.25;
}
`,S1=`
uniform sampler2D tDiffuse;
uniform sampler2D tBokeh;
uniform sampler2D tDepth;
uniform sampler2D tCoverage;
uniform float uDofMix;
uniform vec2 uBlend;
uniform float uAberration;
uniform float uVignette;
uniform float uGrain;
uniform float uFade;
uniform float uStars;
uniform float uTime;
uniform float uAspect;
varying vec2 vUv;
${Sg}
${Gh}
#include <tonemapping_pars_fragment>
float gHash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
void main() {
    vec2 centered = vUv - 0.5;
    float edge = dot(centered, centered);
    // \u8FB9\u7F18\u8272\u5DEE\uFF1A\u7EA2\u84DD\u6CBF\u5F84\u5411\u9519\u5F00\uFF0C\u4E2D\u95F4\u4E0D\u52A8\u3002
    vec2 shift = centered * edge * uAberration;
    vec3 sharp = vec3(
        machiGlowed(vUv + shift).r,
        machiGlowed(vUv).g,
        machiGlowed(vUv - shift).b
    );
    // \u666F\u6DF1\uFF1A\u8FD9\u4E2A\u50CF\u7D20\u81EA\u5DF1\u79BB\u7126\u591F\u591A\uFF08\u8D85\u8FC7\u6563\u666F\u90A3\u4E00\u5C42\u4E00\u4E24\u4E2A\u50CF\u7D20\uFF09\u5C31\u7528\u6563\u666F\uFF1B\u865A\u6389\u7684\u524D\u666F\u76D6\u5230\u8FD9\u91CC\u4E5F\u7528\u6563\u666F\u3002
    vec4 bokeh = texture2D(tBokeh, vUv);
    float depth01 = texture2D(tDepth, vUv).x;
    float own = smoothstep(uBlend.x, uBlend.y, abs(machiCoc(depth01, vUv)));
    float amount = (own + bokeh.a - own * bokeh.a) * uDofMix;
    vec3 color = mix(sharp, bokeh.rgb, clamp(amount, 0.0, 1.0));
#ifndef MACHI_CUTOUT
    // \u6674\u591C\u7684\u661F\u661F\uFF1A\u5929\u7A7A\u50CF\u7D20\u4E0A\u683C\u5B50\u91CC\u7A00\u758F\u7684\u4EAE\u70B9\uFF0C\u5404\u81EA\u6162\u6162\u95EA\u3002
    if (uStars > 0.001 && depth01 > 0.9999) {
        vec2 sp = vec2(vUv.x * uAspect, vUv.y) * 140.0;
        vec2 cell = floor(sp);
        float starSeed = gHash(cell);
        vec2 starAt = vec2(gHash(cell + 3.7), gHash(cell + 9.1)) * 0.6 + 0.2;
        float star = step(0.984, starSeed) * smoothstep(0.24, 0.0, length(fract(sp) - starAt))
            * (0.55 + 0.45 * sin(uTime * (0.8 + starSeed * 3.0) + starSeed * 60.0));
        color += vec3(0.85, 0.9, 1.0) * star * uStars * 1.3 * smoothstep(0.1, 0.55, vUv.y);
    }
#endif
    // \u6697\u89D2\u3002
    vec2 v = centered * vec2(uAspect, 1.0);
    float vignette = smoothstep(1.15, 0.35, length(v) * 1.15);
    color *= mix(1.0, vignette, uVignette);
    // \u9897\u7C92\uFF1A\u8DDF\u4EAE\u5EA6\u8D70\uFF0C\u6697\u90E8\u66F4\u7EC6\u3002
    float grain = gHash(vUv * vec2(1733.0, 977.0) + fract(uTime * 7.31)) - 0.5;
    color += grain * uGrain * (0.25 + dot(color, vec3(0.3333)));
#ifdef MACHI_CUTOUT
    float alpha = depth01 > 0.9999 ? 0.0 : clamp(texture2D(tCoverage, vUv).a, 0.0, 1.0);
    gl_FragColor = vec4(max(color, 0.0), alpha) * uFade;
#else
    gl_FragColor = vec4(max(color, 0.0) * uFade, 1.0);
#endif
    // \u8272\u8C03\u6620\u5C04\u4E0E sRGB \u7F16\u7801\uFF08\u548C three \u7684 OutputPass \u4E00\u6837\uFF0Cdefines \u7531 MachiPost \u6309\u6E32\u67D3\u5668\u7684\u8BBE\u7F6E\u7ED9\uFF09\u3002
#ifdef NEUTRAL_TONE_MAPPING
    gl_FragColor.rgb = NeutralToneMapping(gl_FragColor.rgb);
#endif
#ifdef SRGB_TRANSFER
    gl_FragColor = sRGBTransferOETF(gl_FragColor);
#endif
}
`,yg=i=>{let e=0,t=i/2;for(;t>x1&&e<bg-1;)e+=1,t/=2;let n=Math.min(Mg,Math.max(12,Math.ceil(Math.PI*t*t/4)));return{level:e,levelCoc:t,taps:n,scale:2**(e+1)}},Wh=class extends Vn{constructor(t,n,r,s=!1){super();this.scene=t;let o={uDepthRange:{value:100},uFocus:{value:60},uFocusBand:{value:3},uFocusFalloff:{value:7},uCocRadius:{value:0},uTiltRadius:{value:0}};this.prefilter=Li({uniforms:{...o,...n,tDiffuse:{value:null},tDepth:{value:null},uSourceTexel:{value:new Y}},fragmentShader:v1,defines:s?{MACHI_CUTOUT:""}:{}}),this.downsample=Li({uniforms:{tSource:{value:null},uSourceTexel:{value:new Y}},fragmentShader:y1}),this.gather=Li({uniforms:{tSource:{value:null},uTexel:{value:new Y},uMaxCoc:{value:1},uLevelScale:{value:2},uTaps:{value:12}},fragmentShader:b1}),this.tent=Li({uniforms:{tSource:{value:null},uTexel:{value:new Y}},fragmentShader:M1}),this.material=Li({uniforms:{...o,...n,tDiffuse:{value:null},tBokeh:{value:null},tDepth:{value:null},tCoverage:{value:null},uDofMix:{value:0},uBlend:{value:new Y(1,3)},uAberration:{value:.012},uVignette:{value:.55},uGrain:{value:.035},uStars:{value:0},uFade:{value:1},uTime:{value:0},uAspect:{value:16/9}},fragmentShader:S1,defines:{...s?{MACHI_CUTOUT:""}:{},...r.neutralToneMapping?{NEUTRAL_TONE_MAPPING:""}:{},...r.srgb?{SRGB_TRANSFER:""}:{}},toneMapped:!1})}scene;chain=Array.from({length:bg},jr);work=[jr(),jr()];prefilter;downsample;gather;tent;material;quad=new Qn;fullSize=new Y(1,1);dofEnabled=!0;dofActive=!0;bokeh=yg(0);setSize(t,n){this.fullSize.set(Math.max(1,t),Math.max(1,n)),this.chain.forEach((r,s)=>{let o=2**(s+1);r.setSize(Math.max(1,Math.round(t/o)),Math.max(1,Math.round(n/o)))}),this.material.uniforms.uAspect.value=t/Math.max(1,n)}configure(t,n,r){let s=this.material.uniforms,o=this.fullSize.y,a=Math.max(0,t.coc)*o,l=Math.max(0,t.tilt)*o;this.dofActive=this.dofEnabled&&(a>.5||l>.5),this.bokeh=yg(Math.max(a,l)),s.uDepthRange.value=n,s.uFocus.value=t.focus,s.uFocusBand.value=t.focusBand,s.uFocusFalloff.value=t.focusFalloff,s.uCocRadius.value=this.dofActive?a:0,s.uTiltRadius.value=this.dofActive?l:0,s.uDofMix.value=this.dofActive?1:0,s.uBlend.value.set(.5*this.bokeh.scale,1.5*this.bokeh.scale),s.uAberration.value=t.aberration,s.uVignette.value=t.vignette,s.uGrain.value=t.grain,s.uStars.value=t.stars??0,s.uFade.value=t.fade??1,s.uTime.value=r}draw(t,n,r){this.quad.material=n,t.setRenderTarget(r),this.quad.render(t)}render(t,n){let r=this.material.uniforms,s=this.scene.target.depthTexture,o=this.scene.lit.texture;if(r.tBokeh.value=o,this.dofActive){let{level:a,levelCoc:l,taps:c,scale:h}=this.bokeh,[d]=this.chain;this.prefilter.uniforms.tDiffuse.value=o,this.prefilter.uniforms.tDepth.value=s,this.prefilter.uniforms.uSourceTexel.value.set(1/this.fullSize.x,1/this.fullSize.y),this.draw(t,this.prefilter,d);for(let g=1;g<=a;g+=1){let m=this.chain[g-1];this.downsample.uniforms.tSource.value=m.texture,this.downsample.uniforms.uSourceTexel.value.set(1/m.width,1/m.height),this.draw(t,this.downsample,this.chain[g])}let u=this.chain[a],[f,p]=this.work;f.setSize(u.width,u.height),p.setSize(u.width,u.height);let x=this.gather.uniforms;x.tSource.value=u.texture,x.uTexel.value.set(1/u.width,1/u.height),x.uMaxCoc.value=l,x.uLevelScale.value=h,x.uTaps.value=c,this.draw(t,this.gather,f),this.tent.uniforms.tSource.value=f.texture,this.tent.uniforms.uTexel.value.set(1/u.width,1/u.height),this.draw(t,this.tent,p),r.tBokeh.value=p.texture}r.tDiffuse.value=o,r.tDepth.value=s,r.tCoverage.value=this.scene.target.texture,this.draw(t,this.material,this.renderToScreen?null:n)}dispose(){this.chain.forEach(t=>t.dispose()),this.work.forEach(t=>t.dispose()),this.prefilter.dispose(),this.downsample.dispose(),this.gather.dispose(),this.tent.dispose(),this.material.dispose(),this.quad.dispose()}};var E1=4,_1=i=>{let e=new Set;return Object.values(i).forEach(t=>{t instanceof fi?e.add(t):Array.isArray(t)&&t.forEach(n=>{n instanceof fi&&e.add(n)})}),e},Eg=(i,e,t)=>{let n=new ki(i,e);n.type=vi;let r=new Nt(i,e,{type:Kt,samples:t,depthTexture:n});return r.texture.name="machi:scene",r},Xh=class{constructor(e,t,n,r,s=!1){this.renderer=e;this.sceneGraph=t;this.camera=n;let o=e.getDrawingBufferSize(new Y),a=jr();a.texture.name="machi:lit",a.setSize(o.x,o.y),this.scene={target:Eg(o.x,o.y,r.samples),lit:a},this.composer=new Nh(e,new Nt(o.x,o.y,{type:Ln,depthBuffer:!1})),this.black.needsUpdate=!0,this.atmosphere=new zh(this.scene,s),this.composer.addPass(this.atmosphere),this.bloom=new Vh(this.scene,E1,.5,.62,.86),this.composer.addPass(this.bloom),this.streaks=new kh(this.scene,this.glow),this.composer.addPass(this.streaks),this.lens=new Wh(this.scene,this.glow,{neutralToneMapping:e.toneMapping===ys,srgb:Mt.getTransfer(e.outputColorSpace)===Lt},s),this.composer.addPass(this.lens),this.fxaa=new Oh,this.composer.addPass(this.fxaa),this.smaa=new Hh;let l=this.smaa;[l._edgesRT,l._weightsRT].forEach(c=>{c&&(c.texture.type=Ln)}),this.composer.addPass(this.smaa),this.setQuality(r)}renderer;sceneGraph;camera;composer;scene;atmosphere;bloom;streaks;lens;fxaa;smaa;glow=xg();black=new pr(new Uint8Array([0,0,0,255]),1,1);bufferSize=new Y;bloomAllowed=!0;streaksAllowed=!0;bloomStrength=.5;streakStrength=.55;get sceneTarget(){return this.scene.target}setSize(){let{x:e,y:t}=this.renderer.getDrawingBufferSize(this.bufferSize);this.composer.setPixelRatio(1),this.composer.setSize(e,t),this.scene.target.setSize(e,t),this.scene.lit.setSize(e,t)}setQuality(e){let t=this.scene.target;t.samples!==e.samples&&(this.scene.target=Eg(t.width,t.height,e.samples),t.depthTexture?.dispose(),t.dispose()),this.atmosphere.material.uniforms.uInkScale.value=e.inkScale,this.bloomAllowed=e.bloom,this.streaksAllowed=e.streaks,this.lens.dofEnabled=e.dof,this.fxaa.enabled=e.postAA==="fxaa",this.smaa.enabled=e.postAA==="smaa",this.applyGlow()}compile(){let e=this.composer.passes.filter(a=>a!==this.fxaa&&a!==this.smaa||a.enabled),t=e[e.length-1],n=new Dt;n.setAttribute("position",new tt([-1,3,0,-1,-1,0,3,-1,0],3)),n.setAttribute("uv",new tt([0,2,0,0,2,0],2));let r=new Ae(n),s=new si(-1,1,1,-1,0,1),o=new ps;e.forEach(a=>{_1(a).forEach(l=>{r.material=l,ws(this.renderer,this.composer.renderTarget1,r,s,o),a===t&&ws(this.renderer,null,r,s,o)})}),r.geometry.dispose()}setGlow(e,t){e===this.bloomStrength&&t===this.streakStrength||(this.bloomStrength=e,this.streakStrength=t,this.applyGlow())}applyGlow(){this.bloom.strength=this.bloomStrength,this.bloom.enabled=this.bloomAllowed&&this.bloomStrength>.005,this.streaks.enabled=this.streaksAllowed&&this.streakStrength>.005,this.glow.tBloom.value=this.bloom.enabled?this.bloom.texture:this.black,this.glow.tStreak.value=this.streaks.enabled?this.streaks.texture:this.black,this.glow.uStreakStrength.value=this.streakStrength}render(e,t,n,r){let s=this.camera,o=s.far-s.near,a=this.atmosphere.material.uniforms;a.uDepthRange.value=o,a.uThreshold.value=Math.max(.004,e*a.uInkScale.value*.7),a.uProjInv.value.copy(s.projectionMatrixInverse),a.uCamWorld.value.copy(s.matrixWorld),a.uTime.value=n.time,a.uMistColor.value.copy(n.mistColor),a.uMistAmount.value=n.mistAmount,a.uCloudColor.value.copy(n.cloudColor),a.uCloudAmount.value=n.cloudAmount,a.uHaze.value=n.haze,a.uHazeRange.value.set(t-s.near-8,t-s.near+14),a.uLightning.value=n.lightning,a.uGlowA.value.copy(n.glowA),a.uGlowColorA.value.copy(n.glowColorA),a.uGlowB.value.copy(n.glowB),a.uGlowColorB.value.copy(n.glowColorB),a.uWind.value.copy(n.wind),this.lens.configure({...r,focus:r.focus-s.near,stars:n.stars},o,n.time),this.renderer.setRenderTarget(this.scene.target),this.renderer.clear(),this.renderer.render(this.sceneGraph,s),this.composer.render()}dispose(){this.atmosphere.dispose(),this.bloom.dispose(),this.streaks.dispose(),this.lens.dispose(),this.black.dispose(),this.fxaa.dispose(),this.smaa.dispose(),this.composer.dispose(),this.scene.target.depthTexture?.dispose(),this.scene.target.dispose(),this.scene.lit.dispose()}};var _g=(i,e)=>{let t=8/i.aperture,n=i.dofRange/Math.max(.001,e);return{focusBand:3.4*n/t,focusFalloff:7.5*n/Math.sqrt(t),coc:.012*i.dof*t,tilt:.012*Math.max(1,i.dof)*i.tiltShift}};var Tg="balanced";var w1={off:0,low:1024,high:2048},A1={off:0,low:.3,high:.5},R1=2,wg=3,C1=2,P1=1,L1=4,Ag={high:"low",low:"off",off:"off"},I1={smaa:"fxaa",fxaa:"off"},D1={1:.75,.75:.5},mf=[i=>i.antialias==="ssaa"?{...i,antialias:"smaa",msaa:!0}:i.renderScale>1?{...i,renderScale:1}:null,i=>i.antialias==="smaa"&&i.msaa?{...i,msaa:!1}:null,i=>i.glow?{...i,glow:!1}:null,i=>i.reflections!=="off"?{...i,reflections:Ag[i.reflections]}:null,i=>i.dof?{...i,dof:!1}:null,i=>{let e=D1[i.renderScale];return e?{...i,renderScale:e}:null},i=>{let e=I1[i.antialias];return e?{...i,antialias:e}:null},i=>i.shadows!=="off"?{...i,shadows:Ag[i.shadows]}:null],Rg=21,B1=1e3/90,F1=1.33,N1=2,O1=.95,U1=1.2,gf=()=>({refresh:0,slowChecks:0,degradedAverage:0,displayFloor:0}),H1=i=>i>0?Math.min(Rg,Math.max(B1,i*F1)):Rg,Cg=(i,e)=>{let t=[...e].sort((u,f)=>u-f),n=t[Math.floor(t.length*.1)]??0,r=t[Math.floor(t.length*.9)]??0,s=e.reduce((u,f)=>u+f,0)/Math.max(1,e.length),o=i.degradedAverage>0&&s>=i.degradedAverage*O1&&r<=n*U1,a=o?n:i.displayFloor,l=i.refresh>0&&!o?Math.min(i.refresh,n):n,c=Math.max(l,a),h=H1(c);if(s<=h)return{state:{refresh:c,slowChecks:0,degradedAverage:0,displayFloor:a},degrade:!1,average:s,threshold:h};let d=i.slowChecks+1;return d<N1?{state:{refresh:c,slowChecks:d,degradedAverage:0,displayFloor:a},degrade:!1,average:s,threshold:h}:{state:{refresh:c,slowChecks:0,degradedAverage:s,displayFloor:a},degrade:!0,average:s,threshold:h}},z1=(i,e)=>({renderScale:i.renderScale==="global"?e.scale:i.renderScale,antialias:i.antialias==="global"?e.antialias==="off"?"off":"smaa":i.antialias,msaa:!0,shadows:i.shadows,reflections:i.reflections,glow:i.glow,dof:!0}),Pg=(i,e)=>{let t=z1(i,e.previewMode?Tg:e.global),n=i.adaptive&&!e.previewMode?Math.max(0,Math.floor(e.degrade)):0,r=0;for(let f=0,p=0;r<n&&p<mf.length;f+=1){let x=mf[f%mf.length](t);x?(t=x,r+=1,p=0):p+=1}let{antialias:s,shadows:o,glow:a,renderScale:l}=t;e.previewMode&&(s==="ssaa"&&(s="smaa"),o==="high"&&(o="low"),a=!1,l=1);let c=Math.min(Math.max(1,e.devicePixelRatio||1),R1),h=e.previewMode?P1:c*Math.min(1,l),d=l>1?Math.max(h,Math.min(h*l,wg)):h,u=s==="ssaa"?Math.max(d,Math.min(d*C1,wg)):d;return{pixelRatio:u,samples:s==="smaa"&&t.msaa&&!e.previewMode?L1:0,postAA:s==="fxaa"?"fxaa":s==="smaa"?"smaa":"none",inkScale:u/h,shadowMapSize:w1[o],reflectionScale:A1[t.reflections],bloom:a,streaks:a,dof:t.dof,antialias:s,renderScale:l,degrade:r}};var Dn=1,Yh=class{target;textureMatrix=new Ve;mirror=new si;up=new _;lookTarget=new _;forward=new _;scale;planeY;constructor(e,t){this.planeY=e,this.scale=t,this.target=new Nt(1,1,{type:Kt,depthBuffer:!0,generateMipmaps:!0,minFilter:er}),this.target.texture.name="machi:reflection",this.mirror.layers.set(Dn)}setSize(e,t){this.target.setSize(Math.max(1,Math.round(e*this.scale)),Math.max(1,Math.round(t*this.scale)))}setScale(e,t,n){this.scale=e,this.setSize(t,n)}compile(e,t){let n=t.background,r=t.fog;t.background=null,t.fog=null;try{ws(e,this.target,t,this.mirror,t,s=>s.layers.test(this.mirror.layers))}finally{t.background=n,t.fog=r}}render(e,t,n){let r=this.planeY;this.mirror.left=n.left,this.mirror.right=n.right,this.mirror.top=n.top,this.mirror.bottom=n.bottom,this.mirror.near=n.near,this.mirror.far=n.far,this.mirror.zoom=n.zoom,this.mirror.updateProjectionMatrix(),this.mirror.position.set(n.position.x,2*r-n.position.y,n.position.z),n.getWorldDirection(this.forward),this.lookTarget.copy(n.position).add(this.forward),this.lookTarget.y=2*r-this.lookTarget.y,this.up.set(0,1,0).applyQuaternion(n.quaternion),this.up.y=-this.up.y,this.mirror.up.copy(this.up),this.mirror.lookAt(this.lookTarget),this.mirror.updateMatrixWorld(),this.textureMatrix.set(.5,0,0,.5,0,.5,0,.5,0,0,.5,.5,0,0,0,1).multiply(this.mirror.projectionMatrix).multiply(this.mirror.matrixWorldInverse);let s=t.background,o=t.fog,a=e.getRenderTarget(),l=e.getClearColor(new re),c=e.getClearAlpha(),h=e.shadowMap.autoUpdate;t.background=null,t.fog=null,e.shadowMap.autoUpdate=!1,e.setRenderTarget(this.target),e.setClearColor(0,1),e.clear(),e.render(t,this.mirror),e.setRenderTarget(a),e.setClearColor(l,c),e.shadowMap.autoUpdate=h,t.background=s,t.fog=o}dispose(){this.target.dispose()}};var As=9.5,Kh=4,vf=`
uniform vec4 uRoofs[${Kh}];
uniform float uRoofY[${Kh}];
uniform float uGroundY;
uniform float uHalf;
float kGround(vec2 p) {
    float ground = uGroundY;
    for (int i = 0; i < ${Kh}; i++) {
        vec4 r = uRoofs[i];
        if (p.x > r.x && p.x < r.z && p.y > r.y && p.y < r.w) ground = max(ground, uRoofY[i]);
    }
    return ground;
}
float kHash1(float n) { return fract(sin(n) * 43758.5453123); }
`,k1=`
uniform float uTime;
uniform vec2 uWind;
uniform float uLength;
uniform float uSpeed;
uniform float uDensity;
uniform vec4 uGlints[3];
attribute vec4 aSeed;
attribute float aEnd;
varying float vAlpha;
varying float vGlint;
${vf}
void main() {
    vec2 base = aSeed.xy;
    float ground = kGround(base);
    float fall = ${As.toFixed(2)} - ground;
    float speed = uSpeed * (0.85 + 0.3 * aSeed.w);
    float y = ${As.toFixed(2)} - mod(uTime * speed + aSeed.z * fall, fall);
    float drop = ${As.toFixed(2)} - y;
    vec3 head = vec3(base.x + uWind.x * drop, y, base.y + uWind.y * drop);
    vec3 dir = normalize(vec3(-uWind.x, 1.0, -uWind.y));
    vec3 position = head + dir * uLength * aEnd * (0.75 + 0.5 * aSeed.w);
    position.y = max(position.y, ground);
    float inside = step(abs(head.x), uHalf + 0.1) * step(abs(head.z), uHalf + 0.1);
    float visible = step(aSeed.w, uDensity);
    vAlpha = (1.0 - aEnd * 0.85) * inside * visible * smoothstep(0.0, 0.6, y - ground);
    // \u843D\u8FDB\u706F\u5149\u91CC\u7684\u96E8\u4E1D\u88AB\u7167\u4EAE\uFF08\u573A\u666F\u7ED9\u7684\u51E0\u5904\u706F\uFF09\u3002
    vGlint = 0.0;
    for (int i = 0; i < 3; i++) {
        vec3 d = head - uGlints[i].xyz;
        vGlint += exp(-dot(d, d) / (uGlints[i].w * uGlints[i].w));
    }
    gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0);
}
`,G1=`
uniform vec3 uColor;
uniform vec3 uGlintColor;
uniform float uOpacity;
varying float vAlpha;
varying float vGlint;
void main() {
    float glint = min(1.0, vGlint);
    vec3 color = mix(uColor, uGlintColor, glint) * (1.0 + 2.2 * glint);
    gl_FragColor = vec4(color * vAlpha * uOpacity, 1.0);
    #include <tonemapping_fragment>
    #include <colorspace_fragment>
}
`,V1=`
uniform float uTime;
uniform float uRate;
uniform float uDensity;
attribute vec4 aSeed;
varying vec2 vUv;
varying float vLife;
${vf}
void main() {
    float cycle = uTime * uRate * (0.8 + 0.4 * aSeed.w) + aSeed.z;
    float index = floor(cycle);
    float life = fract(cycle);
    vec2 p = vec2(kHash1(index * 12.9898 + aSeed.x * 78.233), kHash1(index * 39.346 + aSeed.y * 11.135)) * 2.0 - 1.0;
    p *= uHalf - 0.05;
    float ground = kGround(p);
    float visible = step(aSeed.w, uDensity);
    float size = (0.06 + 0.24 * life) * visible;
    vUv = uv;
    vLife = life;
    vec3 local = vec3(position.x * size, 0.0, position.y * size);
    vec4 world = modelMatrix * vec4(local + vec3(p.x, ground + 0.012, p.y), 1.0);
    gl_Position = projectionMatrix * viewMatrix * world;
}
`,W1=`
uniform vec3 uColor;
varying vec2 vUv;
varying float vLife;
void main() {
    float d = length(vUv - 0.5) * 2.0;
    float ring = smoothstep(0.62, 0.86, d) * (1.0 - smoothstep(0.86, 1.0, d));
    float alpha = ring * (1.0 - vLife) * 1.1;
    gl_FragColor = vec4(uColor * alpha, 1.0);
    #include <tonemapping_fragment>
    #include <colorspace_fragment>
}
`,X1=`
uniform float uTime;
attribute vec4 aDrip; // x, z, \u8D77\u70B9\u9AD8\u5EA6, \u843D\u70B9\u9AD8\u5EA6
attribute vec2 aTiming; // \u5468\u671F, \u76F8\u4F4D
varying vec2 vUv;
varying float vMode;
varying float vFade;
void main() {
    float height = aDrip.z - aDrip.w;
    float fallTime = sqrt(2.0 * height / 9.8);
    float splashTime = 0.28;
    float t = mod(uTime + aTiming.y * aTiming.x, aTiming.x);
    vec3 right = vec3(viewMatrix[0][0], viewMatrix[1][0], viewMatrix[2][0]);
    vec3 up = vec3(viewMatrix[0][1], viewMatrix[1][1], viewMatrix[2][1]);
    vec3 world;
    if (t < fallTime) {
        // \u4E0B\u843D\uFF1A\u8D8A\u843D\u8D8A\u62C9\u957F\u7684\u6C34\u6EF4\uFF0C\u671D\u955C\u5934\u7684\u5C0F\u7AD6\u6761\u3002
        float y = aDrip.z - 0.5 * 9.8 * t * t;
        float stretch = 0.03 + 0.05 * (t / fallTime);
        world = vec3(aDrip.x, y, aDrip.y) + right * position.x * 0.026 + vec3(0.0, 1.0, 0.0) * position.y * stretch;
        vMode = 0.0;
        vFade = 1.0;
    } else if (t < fallTime + splashTime) {
        // \u6E85\u5F00\uFF1A\u5730\u4E0A\u4E00\u4E2A\u6269\u6563\u7684\u6241\u5706\u73AF\u3002
        float s = (t - fallTime) / splashTime;
        world = vec3(aDrip.x + position.x * (0.05 + 0.16 * s), aDrip.w + 0.014, aDrip.y + position.y * (0.05 + 0.16 * s));
        vMode = 1.0;
        vFade = 1.0 - s;
    } else {
        world = vec3(0.0, -50.0, 0.0);
        vMode = 0.0;
        vFade = 0.0;
    }
    vUv = uv;
    gl_Position = projectionMatrix * viewMatrix * vec4(world, 1.0);
}
`,Y1=`
uniform float uTime;
uniform vec2 uWind;
uniform float uDensity;
uniform float uPixelsPerUnit;
uniform vec4 uGlints[3];
attribute vec4 aSeed;
varying float vAlpha;
varying float vGlint;
${vf}
void main() {
    vec2 base = aSeed.xy;
    float ground = kGround(base);
    float fall = ${As.toFixed(2)} - ground;
    float speed = 0.75 + 0.45 * aSeed.w;
    float y = ${As.toFixed(2)} - mod(uTime * speed + aSeed.z * fall, fall);
    float drop = ${As.toFixed(2)} - y;
    // \u5DE6\u53F3\u98D8\uFF1A\u4E24\u5C42\u4E0D\u540C\u5468\u671F\u7684\u6446\uFF0C\u52A0\u4E0A\u98CE\u3002
    float sway = sin(uTime * 1.1 + aSeed.z * 40.0) * 0.22 + sin(uTime * 2.3 + aSeed.w * 23.0) * 0.08;
    vec3 position = vec3(base.x + uWind.x * drop * 0.6 + sway, y, base.y + uWind.y * drop * 0.6 + sway * 0.6);
    float inside = step(abs(position.x), uHalf + 0.1) * step(abs(position.z), uHalf + 0.1);
    float visible = step(aSeed.w, uDensity);
    vAlpha = inside * visible * smoothstep(0.0, 0.35, y - ground);
    vGlint = 0.0;
    for (int i = 0; i < 3; i++) {
        vec3 d = position - uGlints[i].xyz;
        vGlint += exp(-dot(d, d) / (uGlints[i].w * uGlints[i].w));
    }
    gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0);
    gl_PointSize = (0.05 + 0.06 * aSeed.w) * uPixelsPerUnit * visible;
}
`,K1=`
uniform vec3 uColor;
uniform vec3 uGlintColor;
varying float vAlpha;
varying float vGlint;
void main() {
    float d = length(gl_PointCoord - 0.5) * 2.0;
    float alpha = (1.0 - smoothstep(0.35, 1.0, d)) * vAlpha;
    if (alpha < 0.01) discard;
    vec3 color = mix(uColor, uGlintColor, min(1.0, vGlint) * 0.6);
    gl_FragColor = vec4(color, alpha * 0.9);
    #include <tonemapping_fragment>
    #include <colorspace_fragment>
}
`,q1=`
uniform vec3 uColor;
uniform float uAmount;
varying vec2 vUv;
varying float vMode;
varying float vFade;
void main() {
    vec2 c = vUv - 0.5;
    float alpha;
    if (vMode < 0.5) {
        alpha = 1.0 - smoothstep(0.3, 0.5, length(c * vec2(1.0, 0.55)));
    } else {
        float d = length(c) * 2.0;
        alpha = smoothstep(0.6, 0.85, d) * (1.0 - smoothstep(0.85, 1.0, d)) * 0.8;
    }
    gl_FragColor = vec4(uColor * alpha * vFade * 1.3 * uAmount, 1.0);
    #include <tonemapping_fragment>
    #include <colorspace_fragment>
}
`,xf=i=>(i.transparent=!0,i.depthWrite=!1,i.blending=$t,i),qh=class{constructor(e,t,n,r){this.blend=t;this.group.name="Weather";let s=Array.from({length:Kh},(P,L)=>n.roofs[L]),o={uRoofs:{value:s.map(P=>P?new qe(P.x0,P.z0,P.x1,P.z1):new qe(0,0,0,0))},uRoofY:{value:s.map(P=>P?.y??-100)},uGroundY:{value:n.groundY},uHalf:{value:n.half}},a=n.half,l=n.glints;this.glintRadii=[0,1,2].map(P=>l[P]?.radius??.001);let c=new Y(Math.sin(n.windYaw),Math.cos(n.windYaw)).multiplyScalar(n.windSlant),h=new Dt,d=new Float32Array(r.rain*2*4),u=new Float32Array(r.rain*2),f=new Float32Array(r.rain*2*3);for(let P=0;P<r.rain;P+=1){let L=[(Math.random()*2-1)*(a+.6),(Math.random()*2-1)*(a+.6),Math.random(),Math.random()];for(let O=0;O<2;O+=1)d.set(L,(P*2+O)*4),u[P*2+O]=O}h.setAttribute("position",new nn(f,3)),h.setAttribute("aSeed",new nn(d,4)),h.setAttribute("aEnd",new nn(u,1)),h.boundingSphere=new wi(new _(0,As/2,0),14),this.rainMaterial=e.track(xf(new at({vertexShader:k1,fragmentShader:G1,uniforms:{...o,uTime:{value:0},uWind:{value:c},uLength:{value:.42},uSpeed:{value:11},uDensity:{value:.8},uColor:{value:new re},uGlintColor:{value:new re},uGlints:{value:[0,1,2].map(P=>{let L=l[P];return L?new qe(L.position.x,L.position.y,L.position.z,L.radius):new qe(0,-100,0,.001)})},uOpacity:{value:.3}}})));let p=new Hi(h,this.rainMaterial);p.name="Weather/rain",p.frustumCulled=!1,p.renderOrder=5,this.rain=p;let x=new kr,g=new Fe(1,1);x.index=g.index,x.setAttribute("position",g.getAttribute("position")),x.setAttribute("uv",g.getAttribute("uv"));let m=new Float32Array(r.splash*4);for(let P=0;P<r.splash;P+=1)m.set([Math.random(),Math.random(),Math.random()*10,Math.random()],P*4);x.setAttribute("aSeed",new Zn(m,4)),x.instanceCount=r.splash,this.splashMaterial=e.track(xf(new at({vertexShader:V1,fragmentShader:W1,uniforms:{...o,uTime:{value:0},uRate:{value:1.6},uDensity:{value:.8},uColor:{value:new re}}})));let y=new Ae(x,this.splashMaterial);y.name="Weather/splashes",y.frustumCulled=!1,y.renderOrder=4,this.splashes=y;let S=n.drips.map(P=>[P.x,P.z,P.from,P.to]),v=n.drips.map(P=>[P.period,P.phase]),A=new kr;A.index=g.index,A.setAttribute("position",g.getAttribute("position")),A.setAttribute("uv",g.getAttribute("uv")),A.setAttribute("aDrip",new Zn(new Float32Array(S.flat()),4)),A.setAttribute("aTiming",new Zn(new Float32Array(v.flat()),2)),A.instanceCount=S.length,this.dripMaterial=e.track(xf(new at({vertexShader:X1,fragmentShader:q1,uniforms:{uTime:{value:0},uColor:{value:new re},uAmount:{value:1}}}))),this.dripMaterial.side=wn;let T=new Ae(A,this.dripMaterial);T.name="Weather/drips",T.frustumCulled=!1,T.renderOrder=5,this.drips=T;let R=new Dt,b=new Float32Array(r.snow*4);for(let P=0;P<r.snow;P+=1)b.set([(Math.random()*2-1)*(a+.6),(Math.random()*2-1)*(a+.6),Math.random(),Math.random()],P*4);R.setAttribute("position",new nn(new Float32Array(r.snow*3),3)),R.setAttribute("aSeed",new nn(b,4)),this.snowMaterial=e.track(new at({vertexShader:Y1,fragmentShader:K1,uniforms:{...o,uTime:{value:0},uWind:{value:c},uDensity:{value:.8},uPixelsPerUnit:{value:60},uColor:{value:new re},uGlintColor:{value:new re},uGlints:this.rainMaterial.uniforms.uGlints},transparent:!0,depthWrite:!1}));let w=new zi(R,this.snowMaterial);w.name="Weather/snow",w.frustumCulled=!1,w.renderOrder=5,this.snow=w,this.geometries.push(h,x,A,R,g),this.group.add(p,y,T,w),this.syncColors()}blend;group=new nt;rainMaterial;splashMaterial;dripMaterial;snowMaterial;rain;splashes;drips;snow;geometries=[];glintRadii;syncColors(){let e=this.blend.get("skyBottom").clone().lerp(new re(14674431),.72);this.rainMaterial.uniforms.uColor.value.copy(e),this.rainMaterial.uniforms.uGlintColor.value.copy(this.blend.get("streetLight")).lerp(this.blend.get("interiorLight"),.4),this.splashMaterial.uniforms.uColor.value.copy(e).multiplyScalar(.8),this.dripMaterial.uniforms.uColor.value.copy(e).lerp(this.blend.get("interiorLight"),.25),this.snowMaterial.uniforms.uColor.value.set(16054268).lerp(this.blend.get("hemiSky"),.18),this.snowMaterial.uniforms.uGlintColor.value.copy(this.blend.get("streetLight"))}update(e){let t=Math.min(1,e.rain),n=Math.max(.15,t);this.rain.visible=t>.01,this.splashes.visible=t>.01,this.rainMaterial.uniforms.uTime.value=e.time,this.rainMaterial.uniforms.uDensity.value=Math.min(1,t*4)*(.35+.65*n),this.splashMaterial.uniforms.uTime.value=e.time,this.splashMaterial.uniforms.uDensity.value=Math.min(1,t*4)*(.3+.7*n),this.drips.visible=e.wetness>.05,this.dripMaterial.uniforms.uTime.value=e.time,this.dripMaterial.uniforms.uAmount.value=Math.min(1,e.wetness*1.2);let r=Math.min(1,e.snow);this.snow.visible=r>.01,this.snowMaterial.uniforms.uTime.value=e.time,this.snowMaterial.uniforms.uDensity.value=r*.85,this.snowMaterial.uniforms.uPixelsPerUnit.value=e.pixelsPerUnit,this.rainMaterial.uniforms.uGlints.value.forEach((s,o)=>{s.w=Math.max(.001,this.glintRadii[o]*e.glint)})}dispose(){this.geometries.forEach(e=>e.dispose())}};var Lg=i=>{let e={};return Object.keys(i).forEach(t=>{let n=i[t];typeof n=="string"&&(e[t]=n)}),i.brand.forEach((t,n)=>{e[`brand${n}`]=t}),i.products.forEach((t,n)=>{e[`product${n}`]=t}),Object.entries(i.art).forEach(([t,n])=>{e[t]=n}),e},Zh=class{current=new Map;target=new Map;settled=!0;constructor(e){Object.entries(Lg(e)).forEach(([t,n])=>{this.current.set(t,new re(n)),this.target.set(t,new re(n))})}setTarget(e,t=!1){Object.entries(Lg(e)).forEach(([n,r])=>{let s=this.target.get(n)??new re;s.set(r),this.target.set(n,s),(t||!this.current.has(n))&&this.current.set(n,s.clone())}),this.settled=t}step(e,t=2.4){if(this.settled)return!1;let n=1-Math.exp(-t*e),r=!1;return this.current.forEach((s,o)=>{let a=this.target.get(o);s.lerp(a,n),Math.abs(s.r-a.r)+Math.abs(s.g-a.g)+Math.abs(s.b-a.b)>.002?r=!0:s.copy(a)}),this.settled=!r,!0}derived=new Map;setDerived(e,t){let n=this.derived.get(e);n?n.copy(t):this.derived.set(e,t.clone())}raw(e){return this.current.get(e)??this.current.get("concrete")}get(e){return this.derived.get(e)??this.raw(e)}},Z1=()=>{let i=new Uint8Array([86,146,206,255]),e=new pr(i,i.length,1,po);return e.minFilter=Zt,e.magFilter=Zt,e.generateMipmaps=!1,e.needsUpdate=!0,e},Va=class{constructor(e,t,n="machi"){this.blend=e;this.snow=t;this.prefix=n;this.glass=new Pn({color:e.get("glass"),gradientMap:this.gradient,transparent:!0,opacity:.2,depthWrite:!1}),this.glass.name=`${n}:glass`,this.snowy(this.glass,Jn.glass),this.product=this.snowy(new Pn({color:16777215,gradientMap:this.gradient}),Jn.metal),this.product.name=`${n}:product`}blend;snow;prefix;gradient=Z1();toons=new Map;glows=new Map;glowSpecs=new Map;glowLevels=new Map;glass;product;extra=[];snowy(e,t=Jn.matte){return e.onBeforeCompile=n=>{Dh(n,this.snow),Ih(n,this.snow,t)},e.customProgramCacheKey=()=>"machi-snow",e}toon(e){let t=this.toons.get(e);return t||(t=this.snowy(new Pn({color:e==="white"?16777215:this.blend.get(e),gradientMap:this.gradient}),ag(e)),t.name=`${this.prefix}:${e}`,this.toons.set(e,t)),t}defineGlows(e){Object.entries(e).forEach(([t,n])=>this.glowSpecs.set(t,n))}glow(e){let t=this.glows.get(e);if(!t){if(!this.glowSpecs.has(e))throw new Error(`[Machi] glow role "${e}" is not defined`);t=new Ct({color:16777215}),t.name=`machi:glow:${e}`,this.glows.set(e,t),this.syncGlow(e,t)}return t}setGlowLevel(e,t){if(this.glowLevels.get(e)===t)return;this.glowLevels.set(e,t);let n=this.glows.get(e);n&&this.syncGlow(e,n)}track(e){return this.extra.push(e),e}syncGlow(e,t){let n=this.glowSpecs.get(e);t.color.copy(this.blend.get(n.key)).multiplyScalar(n.level*(this.glowLevels.get(e)??1))}syncColors(){this.toons.forEach((e,t)=>{t!=="white"&&e.color.copy(this.blend.get(t))}),this.glass.color.copy(this.blend.get("glass")),this.glows.forEach((e,t)=>this.syncGlow(t,e))}dispose(){this.toons.forEach(e=>e.dispose()),this.glows.forEach(e=>e.dispose()),this.glass.dispose(),this.product.dispose(),this.extra.forEach(e=>e.dispose()),this.gradient.dispose()}};var Ig=(i,e,t,n)=>{if(!i.has(e)&&i.size>=n){let r=i.keys().next();r.done||i.delete(r.value)}return i.set(e,t),t};var j1=i=>Number.isFinite(i);var Dg=i=>{if(!i)return"fallback";if(i.startsWith("#")){let t=i.slice(1),n=r=>Number.parseInt(r,16);return/^[0-9a-fA-F]{3}$/.test(t)?{r:n(t[0]+t[0]),g:n(t[1]+t[1]),b:n(t[2]+t[2])}:/^[0-9a-fA-F]{6}$/.test(t)?{r:n(t.slice(0,2)),g:n(t.slice(2,4)),b:n(t.slice(4,6))}:"fallback"}let e=i.match(/^rgba?\(([^)]+)\)$/);if(e){let[t,n,r]=e[1].split(",").slice(0,3).map(s=>Number.parseFloat(s.trim()));return[t,n,r].every(j1)?{r:t,g:n,b:r}:"fallback"}return"passthrough"},Bg=new Map,J1=512,Q1=i=>{let e=typeof i=="string"?i.trim():"",t=Bg.get(e);return t===void 0&&(t=Ig(Bg,e,Dg(e),J1)??Dg(e)),{normalized:e,parsed:t}};var Fg=i=>{let{parsed:e}=Q1(i);return typeof e=="string"?null:{...e}};var $1="#4f7cff",Ao=i=>Math.max(0,Math.min(1,i)),rr=i=>Math.max(0,Math.min(255,Math.round(i))),vr=i=>(i%360+360)%360,Rs=i=>{let e=typeof i=="string"?Fg(i):null;return e?{r:rr(e.r),g:rr(e.g),b:rr(e.b)}:null},yf=({r:i,g:e,b:t})=>`#${[i,e,t].map(n=>rr(n).toString(16).padStart(2,"0")).join("")}`,ew=({r:i,g:e,b:t})=>{let n=rr(i)/255,r=rr(e)/255,s=rr(t)/255,o=Math.max(n,r,s),a=Math.min(n,r,s),l=o-a,c=(o+a)/2;if(l===0)return{h:0,s:0,l:c};let h=l/(1-Math.abs(2*c-1)),d;return o===n?d=(r-s)/l%6:o===r?d=(s-n)/l+2:d=(n-r)/l+4,{h:vr(d*60),s:Ao(h),l:Ao(c)}},tw=({h:i,s:e,l:t})=>{let n=vr(i),r=Ao(e),s=Ao(t),o=(1-Math.abs(2*s-1))*r,a=o*(1-Math.abs(n/60%2-1)),l=s-o/2,c=Math.floor(n/60)%6,[h,d,u]=c===0?[o,a,0]:c===1?[a,o,0]:c===2?[0,o,a]:c===3?[0,a,o]:c===4?[a,0,o]:[o,0,a];return{r:rr((h+l)*255),g:rr((d+l)*255),b:rr((u+l)*255)}},ai=i=>{let e=Rs(i);return e?ew(e):null},Jr=i=>yf(tw(i)),Qr=(i,e,t)=>{let n=Rs(i),r=Rs(e);if(!n||!r)return yf(Rs(e)||Rs(i)||Rs($1));let s=Ao(t);return yf({r:n.r+(r.r-n.r)*s,g:n.g+(r.g-n.g)*s,b:n.b+(r.b-n.b)*s})},Wa=i=>{let e=Rs(i);if(!e)return 0;let t=n=>{let r=n/255;return r<=.03928?r/12.92:Math.pow((r+.055)/1.055,2.4)};return .2126*t(e.r)+.7152*t(e.g)+.0722*t(e.b)},jh=(i,e)=>{let t=Wa(i),n=Wa(e),[r,s]=t>n?[t,n]:[n,t];return(r+.05)/(s+.05)},bf=(i,e)=>{let t=Math.abs(vr(i)-vr(e));return Math.min(t,360-t)},Xa=(i,e,t,n=.02,r=50)=>{let s=ai(i);if(!s)return i;let a=Wa(e)>.35?-1:1,l=Jr(s),c=jh(l,e);for(let h=0;h<=r;h+=1){let d=Ao(s.l+a*n*h),u=Jr({...s,l:d}),f=jh(u,e);if(f>c&&(c=f,l=u),f>=t)return u;if(h>0&&(d===0||d===1))break}return l};var nw=.4,Sf=4.5,iw=.22,Ng=[["#f0781e","#f4f1ea","#1f9a52"],["#2f6fd6","#f4f1ea","#58b8ea"],["#1d9a63","#f4f1ea","#2d6cc0"],["#e2402f","#f4f1ea","#f2b520"],["#7a4fd0","#f4f1ea","#f07fae"]],Mf=["#e85d4a","#f2c14e","#4fa3d8","#7ccf7a","#f08cc0","#f4f1ea","#9b7be0","#ff9d4d"],Et={skyTop:"#0e1524",skyBottom:"#26324a",asphalt:"#2a303c",roadPaint:"#c9d1dc",concrete:"#4b5363",curb:"#5f6878",plinthTop:"#20242c",plinthMid:"#3d3a36",plinthLow:"#2b2622",plinthTrim:"#15171c",glass:"#9cc3e6",metal:"#8a94a1",darkMetal:"#383e49",pole:"#979ca4",rubber:"#1c1f26",wire:"#11141a",caution:"#e7b42e",stopRed:"#c7302b",hemiSky:"#3a4b6c",hemiGround:"#141923",moon:"#9cb3dc",skyTopDusk:"#2c2f5c",skyBottomDusk:"#e58a62",hemiSkyDusk:"#8b79a6",hemiGroundDusk:"#30262a",moonDusk:"#ffae78",skyTopDay:"#4d8bd4",skyBottomDay:"#cde4f2",hemiSkyDay:"#bcd6ee",hemiGroundDay:"#5f5b52",moonDay:"#fff0da",interiorLight:"#ffc887",streetLight:"#ffe4b8",vendingLight:"#d4ebff",gold:"#ffc861"},rw=(i,e,t)=>Math.min(t,Math.max(e,i)),sw=(i,e)=>(i?ai(i):null)??ai(e),Ro=i=>{let e=i?ai(i):null;return!!e&&e.s>=iw&&e.l>.08&&e.l<.94},Wn=(i,e=.58,t=.42,n=.62)=>{let r=sw(i,Et.gold);return Jr({h:r.h,s:Math.max(e,r.s),l:rw(r.l,t,n)})},ow=(i,e,t)=>{let n=ai(i),r=ai(e);if(!r||t<=0)return i;let s=bf(n.h,r.h),o=vr(n.h+s)===vr(r.h)?1:-1;return Jr({h:vr(n.h+o*s*t),s:n.s,l:n.l})},Cs=(i,e)=>{let t=ai(e);return!t||t.s<.08?i:ow(i,e,Math.min(.25,t.s*.45))},Ps=(i,e,t)=>yi(`${i}:${e}`)%t,aw=i=>[i.accentColor,...(i.wordColors??[]).map(e=>e.color),i.primaryColor,i.secondaryColor].filter(Ro),lw=(i,e)=>{let t=aw(i);if(t.length===0)return Ng[Ps(e,"brand",Ng.length)];let n=Wn(t[0]),r=ai(n).h,s=t.slice(1).find(a=>bf(ai(a).h,r)>=40),o=s?Wn(s):Jr({...ai(n),h:vr(r+150)});return[n,"#f4f1ea",o]},cw=(i,e,t)=>{let n=Ro(i.accentColor)?i.accentColor:e[0];if(t){let a="#f3eee4",l=Xa(Wn(n,.62,.3,.46),a,Sf);return{base:a,unlit:"#9aa0ab",lit:l}}let r=Qr("#0f1420",Wn(n),.12),s=Ro(i.accentColor)||Ro(e[0])?Wn(n,.62,.64,.74):Et.gold,o=Xa(s,r,Sf);return{base:r,unlit:"#6c7384",lit:o}},hw=(i,e,t)=>{let n=(i.wordColors??[]).map(o=>o.color).filter(Ro).map(o=>Wn(o,.45,.45,.7)),r=[...n,e[0],e[2],...Mf],s=Ps(t,"products",Mf.length);return Array.from({length:8},(o,a)=>r[a<n.length+2?a:n.length+2+(a+s)%Mf.length])},Ls=(i,e,t)=>{let n=i.backgroundColor,r=Wa(n)>nw,s=lw(i,e),o=cw(i,s,r),a=Ro(i.accentColor)?i.accentColor:s[0],l=Cs(Et.skyTop,n),c=Cs(Et.skyBottom,n),h=ai(Qr(Et.interiorLight,Wn(a),.16)),d=Jr({...h,l:Math.max(.72,h.l)}),u=jh("#1b1f27",s[1])>=Sf?"#1b1f27":"#ffffff",f={skyTop:l,skyBottom:c,fog:c,hemiSky:Cs(Et.hemiSky,n),hemiGround:Et.hemiGround,moon:Et.moon,skyTopDusk:Cs(Et.skyTopDusk,n),skyBottomDusk:Et.skyBottomDusk,hemiSkyDusk:Et.hemiSkyDusk,hemiGroundDusk:Et.hemiGroundDusk,moonDusk:Et.moonDusk,skyTopDay:Cs(Et.skyTopDay,n),skyBottomDay:Et.skyBottomDay,hemiSkyDay:Et.hemiSkyDay,hemiGroundDay:Et.hemiGroundDay,moonDay:Et.moonDay,asphalt:Cs(Et.asphalt,n),roadPaint:Et.roadPaint,concrete:Cs(Et.concrete,n),curb:Et.curb,plinthTop:Et.plinthTop,plinthMid:Et.plinthMid,plinthLow:Et.plinthLow,plinthTrim:Et.plinthTrim,glass:Et.glass,metal:Et.metal,darkMetal:Et.darkMetal,pole:Et.pole,rubber:Et.rubber,wire:Et.wire,caution:Et.caution,stopRed:Et.stopRed,interiorLight:d,streetLight:Et.streetLight,vendingLight:Et.vendingLight,brand:s,signBase:s[1],signText:u,boardBase:o.base,boardUnlit:o.unlit,boardLit:o.lit,boardIsLight:r,led:Wn(a,.85,.58,.66),neon:Wn(a,.75,.6,.7),vendingBody:Jr({...ai(s[2]),s:Math.min(.62,Math.max(.35,ai(s[2]).s)),l:.42}),vendingAccent:Wn(s[0],.6,.48,.6),products:hw(i,s,e)};return{...f,art:t?t(i,e,f):{}}};var Jh=class{texture;context;constructor(){let e=document.createElement("canvas");e.width=4,e.height=256,this.context=e.getContext("2d"),this.texture=new Qt(e),this.texture.colorSpace=Gt}paint(e,t){let n=this.context.createLinearGradient(0,0,0,256);n.addColorStop(0,`#${e.getHexString()}`),n.addColorStop(1,`#${t.getHexString()}`),this.context.fillStyle=n,this.context.fillRect(0,0,4,256),this.texture.needsUpdate=!0}dispose(){this.texture.dispose()}};var Co={night:new _(-6.5,14,-5).normalize(),dusk:new _(-11,5.5,6).normalize(),day:new _(-6,16,8).normalize()},Og=17,uw=.012,Qh=class{constructor(e,t){this.blend=e;this.group.name="SkyLights",this.hemi=new ba(16777215,16777215,2.1),this.hemi.name="Lights/hemi",this.moon=new Ea(16777215,1.35),this.moon.name="Lights/moon",this.moon.position.copy(this.direction).multiplyScalar(Og),this.moon.target.position.set(0,0,0),this.moon.castShadow=t>0,this.moon.shadow.mapSize.setScalar(t>0?t:1024);let n=this.moon.shadow.camera;n.left=-9.5,n.right=9.5,n.top=9.5,n.bottom=-9.5,n.near=1,n.far=40,this.moon.shadow.bias=-6e-4,this.moon.shadow.normalBias=.025,this.moon.shadow.radius=3,this.moon.shadow.autoUpdate=!1,this.group.add(this.hemi,this.moon,this.moon.target),this.sync()}blend;group=new nt;moon;hemi;direction=new _().copy(Co.night);shadowDirection=new _().copy(Co.night);sync(){this.hemi.color.copy(this.blend.get("hemiSky")),this.hemi.groundColor.copy(this.blend.get("hemiGround")),this.moon.color.copy(this.blend.get("moon"))}update(e){let t=e.daylight;t<=Xi.dusk?this.direction.lerpVectors(Co.night,Co.dusk,t/Xi.dusk):this.direction.lerpVectors(Co.dusk,Co.day,(t-Xi.dusk)/(1-Xi.dusk)),this.direction.normalize(),this.moon.position.copy(this.direction).multiplyScalar(Og),this.direction.distanceTo(this.shadowDirection)>uw&&(this.shadowDirection.copy(this.direction),this.invalidateShadows()),this.hemi.intensity=e.hemiIntensity*(1+1.5*e.flash),this.moon.intensity=e.sunIntensity*(1+1.2*e.flash)}invalidateShadows(){this.moon.shadow.needsUpdate=!0}settleShadows(){this.direction.equals(this.shadowDirection)||(this.shadowDirection.copy(this.direction),this.invalidateShadows())}setShadowMapSize(e){let t=e>0;this.moon.castShadow!==t&&(this.moon.castShadow=t,this.invalidateShadows()),!(!t||this.moon.shadow.mapSize.x===e)&&(this.moon.shadow.mapSize.set(e,e),this.moon.shadow.map?.dispose(),this.moon.shadow.map=null,this.invalidateShadows())}dispose(){this.moon.shadow.map?.dispose()}};var tu=["konbini","station","kowloon"];var $h="global";var Ug=2;var Hg={high:{renderScale:$h,antialias:$h,shadows:"high",reflections:"high",glow:!0},balanced:{renderScale:$h,antialias:"fxaa",shadows:"low",reflections:"low",glow:!0},low:{renderScale:.75,antialias:"off",shadows:"off",reflections:"off",glow:!1}},zg={...Hg.high,adaptive:!0,revision:Ug},eu={azimuth:0,elevation:0,zoom:1,panX:0,panZ:0},kg={konbini:eu,station:eu,kowloon:eu},Ya={scene:"auto",timeOfDay:"auto",weather:"auto",camera:"default",views:kg,motion:!1,motionSpeed:1,aperture:8,dof:1,dofRange:1,tiltShift:.3,focus:"center",focusOffset:0,simulatedBeat:!0,quality:zg};var JL=["auto",...tu];var Po=(i,e)=>i.scene!=="auto"?i.scene:tu[yi(`machi-scene:${e}`)%tu.length];var Gg=6.5,Ef=9.5,dw=i=>Math.hypot(i.to[0]-i.from[0],i.to[1]-i.from[1]),Lo=(i,e,t,n=.62)=>{if(t.length===0)return null;let r=yi(`car:${e}`),s=Math.floor(i/Ef);for(let o of[s,s-1]){if(bi(r,o,17)>n)continue;let a=o*Ef+bi(r,o,34)*(Ef*.5),l=i-a,c=Math.floor(bi(r,o,51)*t.length);if(!(l<0||l>dw(t[c])/Gg))return{lane:c,distance:l*Gg,colorIndex:Math.floor(bi(r,o,68)*1e3)}}return null};var Vg=i=>"";var _f=100,hn=(i,e)=>`${i.weight} ${e.toFixed(1)}px ${i.stack}`,nu=null,Io=i=>{nu||(nu=document.createElement("canvas").getContext("2d"));let e=new Map,t=hn(i,_f);return n=>{if(!n)return 0;let r=e.get(n);return r===void 0&&(nu.font=t,r=nu.measureText(n).width,e.size>4e3&&e.clear(),e.set(n,r)),r}},$n=(i,e)=>{let t=document.createElement("canvas");return t.width=i,t.height=e,t},Mn=i=>i.getContext("2d"),Mi=(i,e,t,n,r,s,o,a=2.2)=>{let l=[e,...t].map(c=>c?M0(c):null).find(Boolean);i.save(),i.translate(n,r),i.scale(s/24,s/24),i.lineCap="round",i.lineJoin="round",i.strokeStyle=o,i.lineWidth=a,l?i.stroke(Vg(l)):(i.beginPath(),i.arc(12,12,8,0,Math.PI*2),i.stroke()),i.restore()},Is=(i,e,t,n,r,s)=>{i.shadowColor=r,i.shadowBlur=s,i.strokeStyle=r,i.lineWidth=s*.45,i.strokeText(e,t,n),i.shadowBlur=s*.4,i.strokeStyle="#ffffff",i.lineWidth=s*.14,i.strokeText(e,t,n),i.shadowBlur=0},jt=(i,e,t,n,r,s=8)=>{let o=r;i.font=hn(e,o);let a=i.measureText(t).width;return a>n&&(o=Math.max(s,o*n/a)),i.font=hn(e,o),o},Ds=(i,e,t,n)=>{let r=e.match(/[\p{Script=Han}\p{Script=Hiragana}\p{Script=Katakana}\p{Script=Hangul}]|[^\s\p{Script=Han}\p{Script=Hiragana}\p{Script=Katakana}\p{Script=Hangul}]+\s*|\s+/gu)??[],s=[],o="";if(r.forEach(a=>{let l=o+a;o&&i.measureText(l.trimEnd()).width>t?(s.push(o.trimEnd()),o=a.trimStart()):o=l}),o.trim()&&s.push(o.trimEnd()),s.length>n){let a=s.slice(0,n),l=a[n-1];for(;l.length>1&&i.measureText(`${l}\u2026`).width>t;)l=l.slice(0,-1);return a[n-1]=`${l}\u2026`,a}return s},Wg=(i,e)=>{let t=Mn(i),n=i.height/2;t.clearRect(0,0,i.width,i.height),t.textBaseline="middle",t.textAlign="left";let{layout:r,font:s}=e,o=n/r.height,a=i.width/r.width;r.rows.forEach((l,c)=>{let h=l.fontPx;t.font=hn(s,h*a),l.glyphs.forEach(d=>{let u=d.x0*a,f=l.centerY*o,p=e.keywordRanges.find(g=>d.offset>=g.startOffset&&d.offset<g.endOffset);t.fillStyle=e.card&&c===0?e.lit:e.unlit,t.fillText(d.text,u,f);let x=e.card?c===0?e.lit:e.unlit:p?.color??e.lit;t.fillStyle=x,t.fillText(d.text,u,f+n)})})},Xg=(i,e,t)=>{let n=Mn(i),{width:r,height:s}=i;n.fillStyle="#000000",n.fillRect(0,0,r,s),n.textBaseline="middle",n.textAlign="left",n.fillStyle="#ffffff";let o=jt(n,e,t,r*.94,s*.78,s*.4);n.font=hn(e,o);let a=Math.min(r,n.measureText(t).width+s*3);return n.fillText(t,s*1.5,s*.54),a};var li={width:.46,height:1.5,bottom:.62},fw=10,pw=`
uniform float uTime;
uniform float uWind;
uniform float uPhase;
`,mw=`
// \u5E03\u9762\u6CBF\u672C\u5730 +x \u4ECE\u65D7\u6746\u5F80\u5916\uFF0C\u79BB\u65D7\u6746\u8D8A\u8FDC\u6446\u5E45\u8D8A\u5927\u3002
float kFlagU = clamp(position.x / ${li.width.toFixed(3)}, 0.0, 1.0);
float kWave = sin(position.x * 7.0 - uTime * (3.2 + uWind * 2.0) + uPhase + position.y * 1.3)
    + 0.4 * sin(position.x * 13.0 - uTime * 5.1 + uPhase * 1.7);
transformed.z += kWave * kFlagU * (0.035 + 0.05 * uWind);
transformed.x -= abs(kWave) * kFlagU * 0.012;
`,gw=(i,e,t,n,r,s,o)=>{let a=Array.from(t.trim()||" "),l=!/[\p{Script=Han}\p{Script=Hiragana}\p{Script=Katakana}\p{Script=Hangul}]/u.test(t),c=s-r;if(i.textAlign="center",i.textBaseline="middle",l){let f=o*.8;i.font=hn(e,f);let p=i.measureText(t).width;p>c&&(f=f*c/p),i.font=hn(e,f),i.save(),i.translate(n,(r+s)/2),i.rotate(Math.PI/2),i.fillText(t,0,0),i.restore();return}let h=Math.min(o*.82,c/a.length/1.04);i.font=hn(e,h);let d=h*1.04,u=r+(c-d*a.length)/2+d/2;a.forEach((f,p)=>i.fillText(f,n,u+p*d))},Do=class{group=new nt;flags=[];uniforms={uTime:{value:0},uWind:{value:.5}};geometries=[];constructor(e,t){this.group.name="Nobori";let n=new Fe(li.width,li.height,fw,4).translate(li.width/2,li.height/2,0),r=new wt(.018,.022,li.bottom+li.height+.12,6).translate(0,(li.bottom+li.height+.12)/2,0),s=new wt(.012,.012,li.width+.04,5).rotateZ(Math.PI/2).translate(li.width/2,0,0),o=new wt(.14,.16,.12,10).translate(0,.06,0);this.geometries.push(n,r,s,o);let a=e.toon("white"),l=e.toon("darkMetal");t.forEach((c,h)=>{let d=$n(128,416),u=new Qt(d);u.colorSpace=Gt,u.anisotropy=4,this.flags.push({canvas:d,texture:u});let f=e.track(new Pn({map:u,gradientMap:e.gradient,side:wn}));f.emissive.setScalar(.18),f.emissiveMap=u;let p=h*1.9;f.onBeforeCompile=v=>{Object.assign(v.uniforms,this.uniforms,{uPhase:{value:p}}),v.vertexShader=v.vertexShader.replace("#include <common>",`#include <common>
${pw}`).replace("#include <begin_vertex>",`#include <begin_vertex>
${mw}`)},f.customProgramCacheKey=()=>`machi-nobori-${h}`;let x=new nt;x.name=`Nobori${h}`;let g=new Ae(n,f);g.position.y=li.bottom,g.castShadow=!1;let m=new Ae(r,a),y=new Ae(s,a);y.position.y=li.bottom+li.height+.01;let S=new Ae(o,l);x.add(g,m,y,S),x.position.set(c.x,c.y,c.z),x.rotation.y=c.rotationY,this.group.add(x)})}paint(e){this.flags.forEach((t,n)=>{let r=e.faces[n%e.faces.length],s=t.canvas.getContext("2d"),{width:o,height:a}=t.canvas;s.fillStyle=r.background,s.fillRect(0,0,o,a),s.fillStyle="rgba(255,255,255,0.85)",s.fillRect(0,a*.03,o,a*.012),s.fillRect(0,a*.955,o,a*.012),s.fillStyle="rgba(0,0,0,0.18)",s.fillRect(0,0,o*.08,a),s.fillStyle=r.ink;let l=a*.07;if(r.icon){let c=o*.62;Mi(s,r.icon,e.fallbacks,(o-c)/2+o*.03,l,c,r.ink,2.2),l+=c+a*.03}gw(s,e.font,r.text,o*.53,l,a*.93,o),t.texture.needsUpdate=!0})}update(e,t){this.uniforms.uTime.value=e,this.uniforms.uWind.value=t}dispose(){this.flags.forEach(e=>e.texture.dispose()),this.geometries.forEach(e=>e.dispose())}};var Ka=new _;function Ii(i,e,t,n,r,s){let o=2*Math.PI*r/4,a=Math.max(s-2*r,0),l=Math.PI/4;Ka.copy(e),Ka[n]=0,Ka.normalize();let c=.5*o/(o+a),h=1-Ka.angleTo(i)/l;return Math.sign(Ka[t])===1?h*c:a/(o+a)+c+c*(1-h)}var iu=class i extends ri{constructor(e=1,t=1,n=1,r=2,s=.1){let o=r*2+1;if(s=Math.min(e/2,t/2,n/2,s),super(1,1,1,o,o,o),this.type="RoundedBoxGeometry",this.parameters={width:e,height:t,depth:n,segments:r,radius:s},o===1)return;let a=this.toNonIndexed();this.index=null,this.attributes.position=a.attributes.position,this.attributes.normal=a.attributes.normal,this.attributes.uv=a.attributes.uv;let l=new _,c=new _,h=new _(e,t,n).divideScalar(2).subScalar(s),d=this.attributes.position.array,u=this.attributes.normal.array,f=this.attributes.uv.array,p=d.length/6,x=new _,g=.5/o;for(let m=0,y=0;m<d.length;m+=3,y+=2)switch(l.fromArray(d,m),c.copy(l),c.x-=Math.sign(c.x)*g,c.y-=Math.sign(c.y)*g,c.z-=Math.sign(c.z)*g,c.normalize(),d[m+0]=h.x*Math.sign(l.x)+c.x*s,d[m+1]=h.y*Math.sign(l.y)+c.y*s,d[m+2]=h.z*Math.sign(l.z)+c.z*s,u[m+0]=c.x,u[m+1]=c.y,u[m+2]=c.z,Math.floor(m/p)){case 0:x.set(1,0,0),f[y+0]=Ii(x,c,"z","y",s,n),f[y+1]=1-Ii(x,c,"y","z",s,t);break;case 1:x.set(-1,0,0),f[y+0]=1-Ii(x,c,"z","y",s,n),f[y+1]=1-Ii(x,c,"y","z",s,t);break;case 2:x.set(0,1,0),f[y+0]=1-Ii(x,c,"x","z",s,e),f[y+1]=Ii(x,c,"z","x",s,n);break;case 3:x.set(0,-1,0),f[y+0]=1-Ii(x,c,"x","z",s,e),f[y+1]=1-Ii(x,c,"z","x",s,n);break;case 4:x.set(0,0,1),f[y+0]=1-Ii(x,c,"x","y",s,e),f[y+1]=1-Ii(x,c,"y","x",s,t);break;case 5:x.set(0,0,-1),f[y+0]=Ii(x,c,"x","y",s,e),f[y+1]=1-Ii(x,c,"y","x",s,t);break}}static fromJSON(e){return new i(e.width,e.height,e.depth,e.segments,e.radius)}};function Bo(i,e=!1){let t=i[0].index!==null,n=new Set(Object.keys(i[0].attributes)),r=new Set(Object.keys(i[0].morphAttributes)),s={},o={},a=i[0].morphTargetsRelative,l=new Dt,c=0;for(let h=0;h<i.length;++h){let d=i[h],u=0;if(t!==(d.index!==null))return console.error("THREE.BufferGeometryUtils: .mergeGeometries() failed with geometry at index "+h+". All geometries must have compatible attributes; make sure index attribute exists among all geometries, or in none of them."),null;for(let f in d.attributes){if(!n.has(f))return console.error("THREE.BufferGeometryUtils: .mergeGeometries() failed with geometry at index "+h+'. All geometries must have compatible attributes; make sure "'+f+'" attribute exists among all geometries, or in none of them.'),null;s[f]===void 0&&(s[f]=[]),s[f].push(d.attributes[f]),u++}if(u!==n.size)return console.error("THREE.BufferGeometryUtils: .mergeGeometries() failed with geometry at index "+h+". Make sure all geometries have the same number of attributes."),null;if(a!==d.morphTargetsRelative)return console.error("THREE.BufferGeometryUtils: .mergeGeometries() failed with geometry at index "+h+". .morphTargetsRelative must be consistent throughout all geometries."),null;for(let f in d.morphAttributes){if(!r.has(f))return console.error("THREE.BufferGeometryUtils: .mergeGeometries() failed with geometry at index "+h+".  .morphAttributes must be consistent throughout all geometries."),null;o[f]===void 0&&(o[f]=[]),o[f].push(d.morphAttributes[f])}if(e){let f;if(t)f=d.index.count;else if(d.attributes.position!==void 0)f=d.attributes.position.count;else return console.error("THREE.BufferGeometryUtils: .mergeGeometries() failed with geometry at index "+h+". The geometry must have either an index or a position attribute"),null;l.addGroup(c,f,h),c+=f}}if(t){let h=0,d=[];for(let u=0;u<i.length;++u){let f=i[u].index;for(let p=0;p<f.count;++p)d.push(f.getX(p)+h);h+=i[u].attributes.position.count}l.setIndex(d)}for(let h in s){let d=Yg(s[h]);if(!d)return console.error("THREE.BufferGeometryUtils: .mergeGeometries() failed while trying to merge the "+h+" attribute."),null;l.setAttribute(h,d)}for(let h in o){let d=o[h][0].length;if(d!==0){l.morphAttributes=l.morphAttributes||{},l.morphAttributes[h]=[];for(let u=0;u<d;++u){let f=[];for(let x=0;x<o[h].length;++x)f.push(o[h][x][u]);let p=Yg(f);if(!p)return console.error("THREE.BufferGeometryUtils: .mergeGeometries() failed while trying to merge the "+h+" morphAttribute."),null;l.morphAttributes[h].push(p)}}}return l}function Yg(i){let e,t,n,r=-1,s=0;for(let c=0;c<i.length;++c){let h=i[c];if(e===void 0&&(e=h.array.constructor),e!==h.array.constructor)return console.error("THREE.BufferGeometryUtils: .mergeAttributes() failed. BufferAttribute.array must be of consistent array types across matching attributes."),null;if(t===void 0&&(t=h.itemSize),t!==h.itemSize)return console.error("THREE.BufferGeometryUtils: .mergeAttributes() failed. BufferAttribute.itemSize must be consistent across matching attributes."),null;if(n===void 0&&(n=h.normalized),n!==h.normalized)return console.error("THREE.BufferGeometryUtils: .mergeAttributes() failed. BufferAttribute.normalized must be consistent across matching attributes."),null;if(r===-1&&(r=h.gpuType),r!==h.gpuType)return console.error("THREE.BufferGeometryUtils: .mergeAttributes() failed. BufferAttribute.gpuType must be consistent across matching attributes."),null;s+=h.count*t}let o=new e(s),a=new nn(o,t,n),l=0;for(let c=0;c<i.length;++c){let h=i[c];if(h.isInterleavedBufferAttribute){let d=l/t;for(let u=0,f=h.count;u<f;u++)for(let p=0;p<t;p++){let x=h.getComponent(u,p);a.setComponent(u+d,p,x)}}else o.set(h.array,l);l+=h.count*t}return r!==void 0&&(a.gpuType=r),a}var qa=new Map,Kg=new WeakSet,yr=(i,e)=>{let t=qa;qa=i;try{return e()}finally{qa=t}},Vt=(i,e,t,n=.03,r=2)=>{let s=Math.min(n,i/2-.001,e/2-.001,t/2-.001),o=`${i.toFixed(3)}:${e.toFixed(3)}:${t.toFixed(3)}:${s.toFixed(3)}:${r}`,a=qa.get(o);return a||(a=s>.004?new iu(i,e,t,r,s):new ri(i,e,t),qa.set(o,a),Kg.add(a)),a},Le=(i,e,t={})=>{let n=new Ae(i,e);return n.name=t.name??"",n.castShadow=t.castShadow??!0,n.receiveShadow=t.receiveShadow??!0,t.dynamic&&(n.userData.dynamic=!0),n},Me=(i,e,t,n={})=>{let[r,s,o]=e,a=Le(Vt(r,s,o,n.radius??.03),i,n);return a.position.set(t[0],t[1]+s/2,t[2]),n.rotationY&&(a.rotation.y=n.rotationY),a},B=(i,e,t,n,r,s,o,a={})=>Me(i,[Math.abs(t-e),Math.abs(r-n),Math.abs(o-s)],[(e+t)/2,Math.min(n,r),(s+o)/2],a),pt=(i,e,t,n,r={})=>{let s=new wt(r.radiusTop??e,e,t,r.segments??12),o=Le(s,i,r);return o.position.set(n[0],n[1]+t/2,n[2]),o},At=(i,e,t,n,r={})=>{let s=e.distanceTo(t),o=new wt(n,n,s,r.segments??8),a=Le(o,i,r);return a.position.copy(e).add(t).multiplyScalar(.5),a.quaternion.setFromUnitVectors(new _(0,1,0),t.clone().sub(e).normalize()),a},br=(i,e,t,n,r=.012)=>{let s=[];for(let l=0;l<=16;l+=1){let c=l/16,h=e.clone().lerp(t,c);h.y-=n*4*c*(1-c),s.push(h)}let a=new xs(new lo(s),24,r,4,!1);return Le(a,i,{castShadow:!1,receiveShadow:!1})},Pe=(i,...e)=>{let t=new nt;return t.name=i,e.forEach(n=>t.add(n)),t},xw=(i,e)=>{let t=i.index?i.toNonIndexed():i.clone();if(t.applyMatrix4(e),Object.keys(t.attributes).forEach(n=>{n!=="position"&&n!=="normal"&&n!=="uv"&&n!=="color"&&t.deleteAttribute(n)}),t.attributes.normal||t.computeVertexNormals(),!t.attributes.uv){let n=t.attributes.position.count;t.setAttribute("uv",new tt(new Float32Array(n*2),2))}return t.morphAttributes={},t.clearGroups(),t},Bs=i=>{i.updateMatrixWorld(!0),i.children.forEach(e=>{let t=new Ve().copy(e.matrixWorld).invert(),n=new Map,r=[];e.traverse(s=>{if(!(s instanceof Ae)||s instanceof rn||s.userData.dynamic||Array.isArray(s.material))return;let o=s.parent;for(;o&&o!==e;){if(o.userData.dynamic)return;o=o.parent}let a=s.material,l=`${a.uuid}:${s.castShadow?1:0}:${s.receiveShadow?1:0}:${s.layers.mask}`,c=n.get(l);c||(c={material:a,cast:s.castShadow,receive:s.receiveShadow,layers:s.layers.mask,parts:[]},n.set(l,c));let h=new Ve().multiplyMatrices(t,s.matrixWorld);c.parts.push(xw(s.geometry,h)),r.push(s)}),n.forEach(s=>{if(s.parts.length<2){s.parts.forEach(l=>l.dispose());return}s.parts.some(l=>l.attributes.color)&&s.parts.forEach(l=>{if(l.attributes.color)return;let c=l.attributes.position.count;l.setAttribute("color",new tt(new Float32Array(c*3).fill(1),3))});let o=Bo(s.parts,!1);if(s.parts.forEach(l=>l.dispose()),!o)return;let a=new Ae(o,s.material);a.name=`${e.name}:${s.material.name||"merged"}`,a.castShadow=s.cast,a.receiveShadow=s.receive,a.layers.mask=s.layers,a.matrixAutoUpdate=!1,e.add(a)}),r.forEach(s=>{let o=`${s.material.uuid}:${s.castShadow?1:0}:${s.receiveShadow?1:0}:${s.layers.mask}`,a=n.get(o);!a||a.parts.length<2||(s.removeFromParent(),Kg.has(s.geometry)||s.geometry.dispose())})})};var ru=.27,qg={length:3.3,width:1.46},su=["#e8eaee","#aeb5bf","#25292f","#22385f","#b8322e","#f0c23a"],vw=su.length-1,ou=(i=6)=>[new Rn(new _(-1,0,0),i),new Rn(new _(1,0,0),i),new Rn(new _(0,0,-1),i),new Rn(new _(0,0,1),i)],yw=(i,e)=>{let t={value:e.map(s=>new qe(s.normal.x,s.normal.y,s.normal.z,s.constant))},n=i.onBeforeCompile,r=i.customProgramCacheKey;return i.onBeforeCompile=(s,o)=>{n.call(i,s,o),s.uniforms.uMachiBaseClip=t,s.vertexShader=s.vertexShader.replace("#include <common>",`#include <common>
varying vec3 vMachiBaseClip;`).replace("#include <project_vertex>",`#include <project_vertex>
vMachiBaseClip = (modelMatrix * vec4(transformed, 1.0)).xyz;`),s.fragmentShader=s.fragmentShader.replace("#include <common>",`#include <common>
varying vec3 vMachiBaseClip;
uniform vec4 uMachiBaseClip[${e.length}];`).replace("#include <clipping_planes_fragment>",`#include <clipping_planes_fragment>
for (int i = 0; i < ${e.length}; i++) {
    if (dot(uMachiBaseClip[i].xyz, vMachiBaseClip) + uMachiBaseClip[i].w < 0.0) discard;
}`)},i.customProgramCacheKey=()=>`${r.call(i)}:machi-base-clip`,i},$r=(i=!1)=>{let t=document.createElement("canvas");t.width=128,t.height=128;let n=t.getContext("2d"),r=n.createImageData(128,128);for(let o=0;o<128;o+=1)for(let a=0;a<128;a+=1){let l=(a+.5)/128*2-1,c=(o+.5)/128*2-1,h=Math.hypot(l,c),d=i?.45+.55*(1-(l+1)/2):1,u=Math.round(255*Math.max(0,1-h)**1.6*d),f=(o*128+a)*4;r.data[f]=u,r.data[f+1]=u,r.data[f+2]=u,r.data[f+3]=i?255:u}n.putImageData(r,0,0);let s=new Qt(t);return s.colorSpace=In,s},Fo=class{constructor(e,t,n,r,s){this.blend=t;this.lanes=r;this.roadY=s;this.group.name="Traffic";let o=S=>e.track(yw(S,n));this.body=o(e.snowy(new Pn({color:su[0],gradientMap:e.gradient}),Jn.paint));let a=o(e.snowy(new Pn({color:"#1a2130",gradientMap:e.gradient}),Jn.glass)),l=o(e.snowy(new Pn({color:"#15171c",gradientMap:e.gradient})));this.headlight=o(new Ct({color:16777215})),this.taillight=o(new Ct({color:16777215}));let c=o(new Ct({color:new re(1.6,1.25,.6)})),h=$r(),d=$r(!0);this.textures.push(h,d);let u=o(new Ct({color:0,alphaMap:h,transparent:!0,opacity:.55,depthWrite:!1}));this.pool=o(new Ct({map:d,transparent:!0,blending:$t,depthWrite:!1}));let f=(S,v,A,T,R,b)=>{let w=new Ae(S,v);return w.position.set(A,T,R),w.name=b,this.car.add(w),w};f(Vt(qg.length,.56,qg.width,.15),this.body,0,.5,0,"Body"),f(Vt(1.92,.5,1.32,.13),a,-.22,1.02,0,"Cabin"),f(Vt(1.78,.08,1.36,.04),this.body,-.22,1.3,0,"Roof"),this.taxiLamp=f(Vt(.36,.14,.2,.03),c,-.2,1.41,0,"TaxiLamp"),[-1,1].forEach(S=>{let v=f(Vt(.06,.13,.32,.02),this.headlight,1.64,.6,S*.48,"Headlight"),A=f(Vt(.06,.12,.26,.02),this.taillight,-1.64,.64,S*.52,"Taillight");v.layers.enable(Dn),A.layers.enable(Dn)});let p=new wt(ru,ru,.2,14);p.rotateX(Math.PI/2),this.geometries.push(p),[[1.05,.66],[1.05,-.66],[-1.05,.66],[-1.05,-.66]].forEach(([S,v])=>{this.wheels.push(f(p,l,S,ru,v,"Wheel"))});let x=new Fe(3.7,1.9);x.rotateX(-Math.PI/2);let g=new Fe(3.6,2.4);g.rotateX(-Math.PI/2),this.geometries.push(x,g);let m=f(x,u,0,.004,0,"Shadow");m.renderOrder=1;let y=f(g,this.pool,3.4,.008,0,"HeadlightPool");y.renderOrder=1,this.car.children.forEach(S=>{S.castShadow=!1,S.receiveShadow=!1}),this.car.visible=!1,this.group.add(this.car),this.syncColors()}blend;lanes;roadY;group=new nt;car=new nt;body;taxiLamp;wheels=[];headlight;taillight;pool;textures=[];geometries=[];colorIndex=-1;active=!1;syncColors(){this.headlight.color.copy(this.blend.get("streetLight")).multiplyScalar(3.2),this.taillight.color.copy(this.blend.get("stopRed")).multiplyScalar(2.6),this.pool.color.copy(this.blend.get("streetLight")).multiplyScalar(.3)}update(e,t,n){let r=Lo(e,t,this.lanes,n);if(this.active=!!r,this.car.visible=!!r,!r)return;let s=this.lanes[r.lane],o=s.to[0]-s.from[0],a=s.to[1]-s.from[1],l=Math.hypot(o,a),c=r.distance/l;this.car.position.set(s.from[0]+o*c,this.roadY,s.from[1]+a*c),this.car.rotation.y=Math.atan2(-a,o),this.wheels.forEach(d=>{d.rotation.z=-r.distance/ru});let h=r.colorIndex%su.length;h!==this.colorIndex&&(this.colorIndex=h,this.body.color.set(su[h]),this.taxiLamp.visible=h===vw)}dispose(){this.textures.forEach(e=>e.dispose()),this.geometries.forEach(e=>e.dispose())}};var bw=`
varying vec2 vUv;
varying vec3 vNormalView;
varying vec3 vViewDir;
varying vec3 vWorld;
attribute float aGain;
varying float vGain;
void main() {
    vUv = uv;
    vGain = aGain;
    vec4 world = modelMatrix * vec4(position, 1.0);
    vWorld = world.xyz;
    vec4 view = viewMatrix * world;
    vNormalView = normalize(normalMatrix * normal);
    // \u6B63\u4EA4\u6295\u5F71\uFF1A\u89C6\u7EBF\u65B9\u5411\u5904\u5904\u4E00\u6837\u3002
    vViewDir = vec3(0.0, 0.0, 1.0);
    gl_Position = projectionMatrix * view;
}
`,Mw=`
uniform vec3 uColor;
uniform float uTime;
uniform float uLevel;
varying vec2 vUv;
varying vec3 vNormalView;
varying vec3 vViewDir;
varying vec3 vWorld;
varying float vGain;
float cHash(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5453); }
float cNoise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    vec2 u = f * f * (3.0 - 2.0 * f);
    return mix(mix(cHash(i), cHash(i + vec2(1.0, 0.0)), u.x), mix(cHash(i + vec2(0.0, 1.0)), cHash(i + vec2(1.0, 1.0)), u.x), u.y);
}
void main() {
    float facing = abs(dot(normalize(vNormalView), vViewDir));
    // \u63D2\u503C\u51FA\u6765\u7684 uv \u53EF\u80FD\u662F\u6781\u5C0F\u7684\u8D1F\u6570\uFF0Cpow \u7684\u5E95\u5FC5\u987B\u5939\u5230\u975E\u8D1F\uFF0C\u5426\u5219 D3D \u4E0B\u5F97\u5230 NaN\uFF0Cbloom \u4F1A\u628A\u5B83\u94FA\u6EE1\u5168\u5C4F\u3002
    float axial = pow(clamp(vUv.y, 0.0, 1.0), 1.6);
    float haze = 0.7 + 0.6 * cNoise(vec2(vWorld.x * 1.3 + vWorld.z, vWorld.y * 2.0 - uTime * 0.6));
    float alpha = facing * facing * axial * haze * vGain * uLevel;
    gl_FragColor = vec4(uColor * alpha, 1.0);
    #include <tonemapping_fragment>
    #include <colorspace_fragment>
}
`,Sw=(i,e,t,n)=>{let r=i.distanceTo(e),s=new Nr(t,r,20,1,!0);s.translate(0,-r/2,0);let o=e.clone().sub(i).normalize(),a=new Cn().setFromUnitVectors(new _(0,-1,0),o);s.applyQuaternion(a),s.translate(i.x,i.y,i.z);let l=s.getAttribute("position").count;return s.setAttribute("aGain",new tt(new Float32Array(l).fill(n),1)),s},es=class{constructor(e,t,n,r="streetLight"){this.blend=t;this.colorKey=r;let s=n.map(a=>Sw(a.apex,a.target,a.radius,a.gain)),o=s.length===1?s[0]:Bo(s,!1);s.length>1&&s.forEach(a=>a.dispose()),this.material=e.track(new at({vertexShader:bw,fragmentShader:Mw,uniforms:{uColor:{value:new re},uTime:{value:0},uLevel:{value:.55}},transparent:!0,depthWrite:!1,blending:$t,side:wn})),this.mesh=new Ae(o,this.material),this.mesh.name="LightCones",this.mesh.renderOrder=6,this.syncColors()}blend;colorKey;mesh;material;syncColors(){this.material.uniforms.uColor.value.copy(this.blend.get(this.colorKey))}update(e,t){this.material.uniforms.uTime.value=e,this.material.uniforms.uLevel.value=.55*t}dispose(){this.mesh.geometry.dispose()}};var Ew=`
uniform float uTime;
uniform vec2 uWind;
attribute vec4 aSource; // xyz \u51FA\u6C14\u53E3\uFF0Cw \u5468\u671F
attribute vec2 aSeed;   // \u76F8\u4F4D\u3001\u5927\u5C0F
varying vec2 vUv;
varying float vFade;
varying float vSeed;
void main() {
    float life = fract(uTime / aSource.w + aSeed.x);
    float rise = life * 1.6;
    vec3 center = aSource.xyz + vec3(uWind.x * life * 1.8 + sin(life * 6.0 + aSeed.x * 20.0) * 0.08, rise, uWind.y * life * 1.8);
    float size = (0.25 + life * 0.9) * aSeed.y;
    vec3 right = vec3(viewMatrix[0][0], viewMatrix[1][0], viewMatrix[2][0]);
    vec3 up = vec3(viewMatrix[0][1], viewMatrix[1][1], viewMatrix[2][1]);
    vec3 world = center + (right * position.x + up * position.y) * size;
    vUv = uv;
    vFade = smoothstep(0.0, 0.15, life) * (1.0 - smoothstep(0.55, 1.0, life));
    vSeed = aSeed.x * 31.0;
    gl_Position = projectionMatrix * viewMatrix * vec4(world, 1.0);
}
`,_w=`
uniform vec3 uColor;
uniform float uTime;
varying vec2 vUv;
varying float vFade;
varying float vSeed;
float sHash(vec2 p) { return fract(sin(dot(p, vec2(12.7, 61.3))) * 43758.5453); }
float sNoise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    vec2 u = f * f * (3.0 - 2.0 * f);
    return mix(mix(sHash(i), sHash(i + vec2(1.0, 0.0)), u.x), mix(sHash(i + vec2(0.0, 1.0)), sHash(i + vec2(1.0, 1.0)), u.x), u.y);
}
void main() {
    vec2 c = vUv - 0.5;
    float shape = 1.0 - smoothstep(0.15, 0.5, length(c));
    float puff = sNoise(vUv * 3.0 + vec2(vSeed, uTime * 0.2)) * 0.6 + sNoise(vUv * 6.5 - vec2(uTime * 0.3, vSeed)) * 0.4;
    float alpha = shape * smoothstep(0.25, 0.75, puff) * vFade;
    gl_FragColor = vec4(uColor * alpha, 1.0);
    #include <tonemapping_fragment>
    #include <colorspace_fragment>
}
`,ts=class{constructor(e,t,n){this.blend=t;let r=new Fe(1,1),s=new kr;s.index=r.index,s.setAttribute("position",r.getAttribute("position")),s.setAttribute("uv",r.getAttribute("uv"));let o=[],a=[];n.forEach(l=>{for(let c=0;c<l.puffs;c+=1)o.push(l.position.x,l.position.y,l.position.z,l.period),a.push(c/l.puffs,l.size*(.8+.4*(c*7%5)/5))}),s.setAttribute("aSource",new Zn(new Float32Array(o),4)),s.setAttribute("aSeed",new Zn(new Float32Array(a),2)),s.instanceCount=a.length/2,this.material=e.track(new at({vertexShader:Ew,fragmentShader:_w,uniforms:{uTime:{value:0},uWind:{value:new Y},uColor:{value:new re}},transparent:!0,depthWrite:!1,blending:$t})),this.mesh=new Ae(s,this.material),this.mesh.name="Steam",this.mesh.frustumCulled=!1,this.mesh.renderOrder=6,this.syncColors()}blend;mesh;material;syncColors(){this.material.uniforms.uColor.value.copy(this.blend.get("skyBottom")).lerp(new re(14542578),.5).multiplyScalar(.32)}update(e,t){this.material.uniforms.uTime.value=e,this.material.uniforms.uWind.value.copy(t)}dispose(){this.mesh.geometry.dispose()}};var Si=Math.PI/180,Di={half:6,depth:.6,radius:.12},le={road:0,lot:.12,floor:.16},de={inner:2.2,outer:5.5,curbWidth:.16,edgeLineInset:.24},ce={x0:-5.4,x1:.8,z0:-5.4,z1:.4,wall:.18,wallHeight:3.2,roofTop:3.42,parapetTop:3.62,overhang:.12,rightGlassEnd:-2.6,frontPillarEnd:-4.6,glassBottom:.24,glassTop:2.5},Ht={x0:-1.3,x1:.5,height:2.2,panelWidth:.92,slide:.86},un={y0:2.6,y1:3.28,depth:.16},gt={cx:-2.2,cz:-2.65,faceWidth:5.6,faceHeight:2.3,y0:4,azimuth:45*Si},Zg={azimuth:45*Si,elevation:31*Si,zoom:1.58},_t={utilityPole:{x:-5.3,z:1.96,height:7.6},streetLamp:{x:5.74,z:-1.2,height:5.2,arm:1.3},pylon:{x:1.62,z:-5.4,height:4.6},curveMirror:{x:-1.2,z:5.74,height:2.7},stopSign:{x:1.95,z:5.74,height:2.4},vending:{x:.82,z:[-3.25,-4.3],width:1,depth:.74,height:1.83},bikeSlots:[{x:-4.5,z:1.32},{x:-2.85,z:1.36}],trash:{x:-3.55,z:.68},umbrellaStand:{x:-1.62,z:.68},aFrame:{x:.95,z:1.15},groundAc:{x:-5.7,z:[-2,-3.1]},roofAc:[{x:-.1,z:-4.75},{x:-4.85,z:-.35}]};var Bn={half:6,depth:.6,radius:.12},No=i=>{let e=Bn.half*2,n=[{role:"plinthTop",y0:-.1,y1:0,inset:0},{role:"plinthMid",y0:-.3,y1:-.1,inset:.012},{role:"plinthLow",y0:-.52,y1:-.3,inset:.006}].map(s=>{let o=e-s.inset*2,a=Le(Vt(o,s.y1-s.y0,o,Bn.radius,3),i.toon(s.role),{name:`Plinth/${s.role}`});return a.position.set(0,(s.y0+s.y1)/2,0),a}),r=Le(Vt(e+.08,.1,e+.08,Bn.radius+.04,3),i.toon("plinthTrim"),{name:"Plinth/trim"});return r.position.set(0,-Bn.depth+.05,0),Pe("Base/Plinth",...n,r)},Tw=.002,Yi=(i,e,t,n,r,s,o)=>{let a=new Fe(t-e,r-n,1,1);a.rotateX(-Math.PI/2);let l=Le(a,i,{name:o,castShadow:!1,receiveShadow:!0,dynamic:!0});return l.position.set((e+t)/2,s+Tw,(n+r)/2),l};var ww=i=>{let e=Di.half,t=[[-e,de.inner,-e,de.inner],[de.outer,e,-e,de.inner],[-e,de.inner,de.outer,e],[de.outer,e,de.outer,e]],n=i.toon("concrete"),r=i.toon("curb"),s=[];t.forEach(([c,h,d,u],f)=>{s.push(B(n,c+.002,h-.002,le.road,le.lot-.004,d+.002,u-.002,{radius:.01,name:`Lot/slab${f}`}))});let o=de.curbWidth,a=le.lot+.012;return[[-e,de.inner,de.inner-o,de.inner],[de.inner-o,de.inner,-e,de.inner],[de.outer,e,de.inner-o,de.inner],[de.outer,de.outer+o,-e,de.inner],[-e,de.inner,de.outer,de.outer+o],[de.inner-o,de.inner,de.outer,e],[de.outer,e,de.outer,de.outer+o],[de.outer,de.outer+o,de.outer,e]].forEach(([c,h,d,u],f)=>{s.push(B(r,c,h,le.road,a,d,u,{radius:.02,name:`Lot/curb${f}`}))}),Pe("Base/Lots",...s)},Aw=i=>{let e=Di.half,t=[],n={x0:.15,x1:1.95};for(let u=de.inner+.42;u<de.outer-.3;u+=.8)t.push({x:(n.x0+n.x1)/2,z:u+.2,w:n.x1-n.x0,d:.4});let r={z0:-.95,z1:.85};for(let u=de.inner+.42;u<de.outer-.3;u+=.8)t.push({x:u+.2,z:(r.z0+r.z1)/2,w:.4,d:r.z1-r.z0});let s=de.edgeLineInset,o=.1;[[-e,n.x0-.3],[n.x1+.3,de.inner-.1]].forEach(([u,f])=>{t.push({x:(u+f)/2,z:de.inner+s,w:f-u,d:o}),t.push({x:(u+f)/2,z:de.outer-s,w:f-u,d:o})}),[[-e,r.z0-.3],[r.z1+.3,de.inner-.1]].forEach(([u,f])=>{t.push({x:de.inner+s,z:(u+f)/2,w:o,d:f-u}),t.push({x:de.outer-s,z:(u+f)/2,w:o,d:f-u})}),t.push({x:n.x0-.45,z:(de.inner+de.outer)/2+.85,w:.3,d:(de.outer-de.inner)/2-.2}),t.push({x:(de.inner+de.outer)/2-.85,z:r.z0-.45,w:(de.outer-de.inner)/2-.2,d:.3});let c=new Fe(1,1);c.rotateX(-Math.PI/2);let h=new rn(c,i.toon("roadPaint"),t.length);h.name="Base/RoadPaint",h.receiveShadow=!0;let d=new Ve;return t.forEach((u,f)=>{d.makeScale(u.w,1,u.d),d.setPosition(u.x,le.road+.006,u.z),h.setMatrixAt(f,d)}),h},Rw=i=>{let e=i.toon("darkMetal"),t=[],n=Le(new wt(.36,.36,.02,24),e,{name:"Manhole",castShadow:!1});n.position.set(-2.4,le.road+.01,(de.inner+de.outer)/2+.3),t.push(n);let r=Vt(.7,.012,.22,.004),s=new rn(r,e,14);s.name="Grates",s.receiveShadow=!0;let o=new Ve,a=0;for(let l=-5.4;l<de.inner-.6&&a<7;l+=1.1,a+=1)o.makeTranslation(l,le.road+.006,de.inner+.13),s.setMatrixAt(a,o);for(let l=-5.4;l<de.inner-.6&&a<14;l+=1.1,a+=1)o.makeRotationY(Math.PI/2),o.setPosition(de.inner+.13,le.road+.006,l),s.setMatrixAt(a,o);return s.count=a,t.push(s),Pe("Base/Fixtures",...t)},jg=i=>{let e=Di.half,t=Yi(i.toon("asphalt"),-e,e,-e,e,le.road,"Surface/road"),n=[Yi(i.toon("concrete"),-e,de.inner-de.curbWidth,-e,de.inner-de.curbWidth,le.lot,"Surface/lot"),Yi(i.toon("concrete"),de.outer+de.curbWidth,e,-e,de.inner,le.lot,"Surface/farRight"),Yi(i.toon("concrete"),-e,de.inner,de.outer+de.curbWidth,e,le.lot,"Surface/farFront"),Yi(i.toon("concrete"),de.outer+de.curbWidth,e,de.outer+de.curbWidth,e,le.lot,"Surface/farCorner")],r=Pe("Base/Surfaces",t,...n);return r.userData.dynamic=!0,{group:Pe("Base",No(i),ww(i),Aw(i),Rw(i),r),roadSurface:t,lotSurfaces:n}};var Cw=[-1.75,-3.15],Jg=[-4.5,-1.4],Qg=.86,Za=1.45,$g=[.12,.45,.78,1.1],ja={x0:-4.92,x1:-1.32,z0:-5.2,z1:-4.58,height:2.05,doors:5},Pw=(i,e,t)=>{let n=i.toon("shelf"),r=i.toon("darkMetal"),[s,o]=Jg,a=le.floor,l=Qg/2,c=[B(r,s,o,a,a+.1,e-l,e+l,{radius:.015,name:"Kick"}),B(n,s,o,a+.1,a+Za,e-.03,e+.03,{radius:.01,name:"Spine"}),B(n,s-.04,s,a,a+Za+.05,e-l,e+l,{radius:.015,name:"End"}),B(n,o,o+.04,a,a+Za+.05,e-l,e+l,{radius:.015,name:"End"}),B(i.toon("brand0"),o+.04,o+.06,a+Za-.3,a+Za,e-l+.05,e+l-.05,{radius:.005,name:"EndCapSign"})];return $g.slice(1).forEach(h=>{c.push(B(n,s,o,a+h-.025,a+h,e-l,e+l,{radius:.008,name:"Board"}))}),Pe(`Shelf${t}`,...c)},Lw=(i,e,t)=>{let[n,r]=Jg;[-1,1].forEach(s=>{$g.forEach(o=>{let a=n+.06;for(;a<r-.12;){let l=.1+e()*.14,c=.12+e()*.16,h=.18+e()*.14;e()>.08&&t.push({x:a+l/2,y:le.floor+o,z:i+s*(Qg/2-h/2-.04),w:l,h:c,d:h,color:Math.floor(e()*8),shade:.82+e()*.3}),a+=l+.015+e()*.03}})})},Iw=i=>{let e=i.toon("fridgeBody"),t=i.toon("frame"),{x0:n,x1:r,z0:s,z1:o,height:a}=ja,l=le.floor,c=[B(e,n,r,l,l+a,s,s+.06,{radius:.01,name:"Back"}),B(e,n,n+.06,l,l+a,s,o,{radius:.01,name:"Side"}),B(e,r-.06,r,l,l+a,s,o,{radius:.01,name:"Side"}),B(e,n,r,l+a-.22,l+a,s,o,{radius:.015,name:"Header"}),B(e,n,r,l,l+.16,s,o,{radius:.015,name:"Base"})],h=Le(new Fe(r-n-.14,a-.42),i.glow("fridgeGlow"),{name:"Glow",castShadow:!1,receiveShadow:!1});h.position.set((n+r)/2,l+.16+(a-.38)/2,s+.065),c.push(h);for(let f=1;f<=4;f+=1){let p=l+.16+f*.33;c.push(B(i.toon("metal"),n+.06,r-.06,p-.012,p,s+.06,o-.05,{radius:.004,name:"Rack"}))}let d=(r-n)/ja.doors;for(let f=0;f<=ja.doors;f+=1){let p=n+d*f;c.push(B(t,p-.025,p+.025,l+.16,l+a-.22,o-.03,o+.01,{radius:.008,name:"Mullion"})),f<ja.doors&&c.push(B(t,p+d-.1,p+d-.08,l+.8,l+1.3,o+.01,o+.04,{radius:.006,name:"Handle"}))}let u=Le(new Fe(r-n-.08,a-.4),i.glass,{name:"Glass",castShadow:!1,receiveShadow:!1});return u.position.set((n+r)/2,l+.16+(a-.38)/2,o-.005),u.renderOrder=2,c.push(u),Pe("Fridge",...c)},Dw=(i,e)=>{let{x0:t,x1:n,z0:r}=ja;for(let s=0;s<5;s+=1){let o=le.floor+.16+s*.33,a=t+.1;for(;a<n-.14;){let l=.18+i()*.07;e.push({x:a+.04,y:o,z:r+.32,w:.075,h:l,d:.075,color:Math.floor(i()*8),shade:.85+i()*.3}),a+=.11+i()*.02}}},Bw=i=>{let e=i.toon("counter"),t=i.toon("darkMetal"),n=-.38,r=.18,s=-2.55,o=-1.05,a=le.floor,l=[B(e,n,r,a,a+.95,s,o,{radius:.03,name:"Body"}),B(i.toon("brand2"),n-.01,n+.01,a+.62,a+.72,s+.05,o-.05,{radius:.004,name:"Stripe"}),B(i.toon("trim"),n-.04,r+.02,a+.95,a+.99,s-.02,o+.02,{radius:.015,name:"Top"}),B(t,n+.12,n+.42,a+.99,a+1.13,o-.42,o-.12,{radius:.02,name:"Register"}),B(t,n+.4,n+.43,a+1.1,a+1.34,o-.38,o-.16,{radius:.01,name:"Display"}),B(t,n+.08,n+.38,a+.99,a+1.36,s+.12,s+.42,{radius:.02,name:"CoffeeMachine"})],c=Le(new Fe(.2,.14),i.glow("screen"),{name:"Screen",castShadow:!1,receiveShadow:!1});return c.position.set(n+.395,a+1.22,o-.27),c.rotation.y=-Math.PI/2,l.push(c),l.push(B(i.glow("snackCase"),n+.06,n+.5,a+.99,a+1.3,s+.58,s+1.02,{radius:.03,name:"SnackCase",castShadow:!1})),l.push(B(t,n+.04,n+.52,a+1.3,a+1.34,s+.56,s+1.04,{radius:.012,name:"SnackLid"})),Pe("Counter",...l)},Fw=(i,e,t)=>{let n=i.toon("shelf"),r=i.toon("darkMetal"),s=le.floor,o=[B(n,-4.45,-1.65,s,s+.9,.02,.28,{radius:.02,name:"MagazineRack"}),B(i.toon("acUnit"),-5.18,-4.62,s,s+1.12,-.72,-.08,{radius:.04,name:"Copier"}),B(r,-5.2,-4.72,s,s+1.5,-1.72,-1.02,{radius:.04,name:"Atm"}),B(i.toon("frame"),-.92,-.08,s,s+2.05,ce.z0+ce.wall,ce.z0+ce.wall+.04,{radius:.01,name:"StaffDoor"})],a=Le(new Fe(.3,.22),i.glow("screen"),{name:"AtmScreen",castShadow:!1,receiveShadow:!1});a.position.set(-4.715,s+1.12,-1.37),a.rotation.y=Math.PI/2,o.push(a);for(let l=-4.38;l<-1.75;l+=.2+t()*.04)e.push({x:l,y:s+.9,z:.15,w:.17,h:.24,d:.02,color:Math.floor(t()*8),shade:.9+t()*.2});return Pe("Fixtures",...o)},Nw=i=>{let e=[];[-.7,-2.45,-4].forEach(r=>{[-3.9,-2.2,-.5].forEach(s=>e.push([s,r]))});let t=new rn(Vt(1.25,.05,.22,.02),i.glow("ceilingLight"),e.length);t.name="CeilingLights",t.castShadow=!1;let n=new Ve;return e.forEach(([r,s],o)=>{n.makeTranslation(r,ce.wallHeight-.06,s),t.setMatrixAt(o,n)}),t},Tf=(i,e,t,n,r=0)=>{let s=new rn(t,i.product,e.length);s.name=n,s.castShadow=!1,s.receiveShadow=!0;let o=new Uint8Array(e.length),a=new Float32Array(e.length),l=new Ve,c=new Ve().makeRotationX(r);return e.forEach((h,d)=>{l.makeScale(h.w,h.h,h.d).premultiply(c),l.setPosition(h.x,h.y+h.h/2,h.z),s.setMatrixAt(d,l),o[d]=h.color,a[d]=h.shade,s.setColorAt(d,new re(1,1,1))}),{mesh:s,colorIndex:o,shade:a}},ex=(i,e)=>{let t=Gn(e),n=[],r=[],s=[],o=Cw.map((u,f)=>(Lw(u,t,n),Pw(i,u,f)));Dw(t,r);let a=Fw(i,s,t),l=Tf(i,n,Vt(1,1,1,0),"Products"),c=Tf(i,r,new wt(.5,.5,1,8),"Bottles"),h=Tf(i,s,Vt(1,1,1,0),"Magazines",-.25);return{group:Pe("Store/Interior",...o,Iw(i),Bw(i),a,Nw(i),l.mesh,c.mesh,h.mesh),productBatches:[l,c,h]}};var tx=typeof Intl<"u"&&Intl.Segmenter?new Intl.Segmenter(void 0,{granularity:"grapheme"}):null,au=i=>i?tx?Array.from(tx.segment(i),({segment:e})=>e):Array.from(i):[],lu=(i,e,t,n)=>{let r=au(i);if(r.length===0)return[];let o=Math.max(t-e,0)/r.length;return r.map((a,l)=>({char:a,startTime:e+o*l,endTime:l===r.length-1?t:e+o*(l+1),...typeof n=="number"?{wordIndex:n}:{}}))},Ow=(i,e)=>i.syllables?.length?i.syllables.flatMap(t=>lu(t.text,t.startTime,t.endTime,e)):lu(i.text,i.startTime,i.endTime,e),Uw=(i,e,t)=>{if(e.length===0)return t;for(let n=t;n<=i.length-e.length;n+=1){let r=!0;for(let s=0;s<e.length;s+=1)if(i[n+s]!==e[s]){r=!1;break}if(r)return n}return-1},nx=i=>{let e=au(i.fullText);if(e.length===0)return[];if(i.words.length===0)return lu(i.fullText,i.startTime,i.endTime);let t=[],n=0,r=i.startTime;i.words.forEach((s,o)=>{let a=au(s.text);if(a.length===0)return;let l=Uw(e,a,n),c=l>=0?l:n,h=Math.min(c+a.length,e.length);for(let u=n;u<c;u+=1)t[u]={char:e[u],startTime:s.startTime,endTime:s.startTime};let d=Ow(s,o);for(let u=0;u<h-c;u+=1){let f=d[u]??lu(a[u]??"",s.startTime,s.endTime,o)[0];f&&(t[c+u]={...f,char:e[c+u]},r=Math.max(r,f.endTime))}n=Math.max(n,h)});for(let s=0;s<e.length;s+=1)t[s]||(t[s]={char:e[s],startTime:r,endTime:r});return t};var ix={gapMultiplier:2.5,gapMin:1.25,gapMax:3.5,maxLines:6,maxDuration:18,recursiveSplit:!0},Hw=(i,e,t)=>Math.min(t,Math.max(e,i)),zw=i=>{if(i.length===0)return .5;let e=[...i].sort((n,r)=>n-r),t=Math.floor(e.length/2);return e.length%2===0?((e[t-1]??e[t])+e[t])/2:e[t]},rx=i=>i.map((e,t)=>({sourceIndex:t,line:e,renderEndTime:Math.max(e.startTime,Math.min(Ts(e),i[t+1]?.startTime??Number.POSITIVE_INFINITY))})),sx=(i,e=ix)=>{let t=i.slice(1).map((n,r)=>n.startTime-Math.min(Ts(i[r]),n.startTime)).filter(n=>n>0);return Hw(zw(t)*e.gapMultiplier,e.gapMin,e.gapMax)},kw=(i,e)=>i.blockIndex!==void 0&&e.blockIndex!==void 0&&i.blockIndex!==e.blockIndex||i.songPart!==void 0&&e.songPart!==void 0&&i.songPart!==e.songPart,wf=(i,e)=>{let t=[],n=i.lines,r=i.boundary,s=0;for(;(n.length>e.maxLines||n.length>1&&n.at(-1).renderEndTime-n[0].line.startTime>e.maxDuration)&&!(s++>1e3);){let l=n.slice(2,-1).map((d,u)=>({splitIndex:u+2,gap:d.line.startTime-n[u+1].renderEndTime})).filter(d=>!Number.isNaN(d.gap)).sort((d,u)=>u.gap-d.gap)[0]?.splitIndex??Math.min(4,n.length-1),c=Math.max(1,l),h={lines:n.slice(0,c),boundary:r};t.push(...e.recursiveSplit?wf(h,e):[h]),n=n.slice(c),r=t.at(-1).lines.length>=e.maxLines?"line-cap":"duration-cap"}return t.push({lines:n,boundary:r}),t},ox=(i,e,t=ix)=>{let n=[],r={lines:[],boundary:"song-start"};return i.forEach((s,o)=>{let a=i[o-1],l=a?s.line.startTime-a.renderEndTime:0,c=a&&kw(a.line,s.line)?"metadata":a&&l>=e?"time-gap":null;c&&r.lines.length>0&&(n.push(...wf(r,t)),r={lines:[],boundary:c}),r.lines.push(s)}),r.lines.length>0&&n.push(...wf(r,t)),n};var Ja={open:.75,hold:2.6,close:1,lead:.7},ax=Ja.open+Ja.hold+Ja.close,Af=(i,e)=>{let t=i.filter(a=>!Rh(a)&&a.fullText.trim());if(t.length===0)return[];let n=rx(t),r=ox(n,sx(t)),s=[];r.forEach((a,l)=>{if(l===0)return;let c=a.lines[0].line.startTime;s.push(Math.max(0,c-Ja.lead))});let o=[[0,t[0].startTime]];for(let a=1;a<t.length;a+=1)o.push([Ts(t[a-1]),t[a].startTime]);return o.forEach(([a,l])=>{if(!(l-a<e.doorInterval*.6))for(let c=a+e.doorInterval*(.35+e.doorPhase*.4);c<l-ax;c+=e.doorInterval)s.push(c)}),s.sort((a,l)=>a-l).filter((a,l,c)=>l===0||a-c[l-1]>=ax)},Gw=i=>1-(1-i)**3,Vw=i=>i<.5?4*i*i*i:1-(-2*i+2)**3/2,lx=(i,e,t,n)=>{let r=1/0;if(n||i.length===0){let l=e/t.doorInterval+t.doorPhase;r=(l-Math.floor(l))*t.doorInterval}else for(let l=i.length-1;l>=0;l-=1)if(i[l]<=e){r=e-i[l];break}let{open:s,hold:o,close:a}=Ja;return r<0||r>=s+o+a?0:r<s?Gw(r/s):r<s+o?1:1-Vw((r-s-o)/a)};var cx=i=>{let t=document.createElement("canvas");t.width=128,t.height=128;let n=t.getContext("2d"),r=n.createImageData(128,128);for(let o=0;o<128;o+=1)for(let a=0;a<128;a+=1){let l=(a+.5)/128*2-1,c=(o+.5)/128*2-1,h=i?Math.hypot(l,c):Math.max(Math.abs(l)*.9,Math.abs(c)),d=Math.max(0,1-h),u=i?1:.55+.45*(1-(c+1)/2),f=Math.round(255*d*d*u),p=(o*128+a)*4;r.data[p]=f,r.data[p+1]=f,r.data[p+2]=f,r.data[p+3]=255}n.putImageData(r,0,0);let s=new Qt(t);return s.colorSpace=In,s},cu=class{constructor(e,t,n){this.blend=e;this.group.name="KonbiniLights";let r=(l,c,h,d)=>{let u=new xr(16777215,l,c,2);return u.position.set(...h),u.name=d,u};this.interior=[r(9,9,[-3.2,ce.wallHeight-.45,-1.6],"Lights/interior0"),r(8,9,[-1,ce.wallHeight-.45,-3.6],"Lights/interior1")],this.spill=[r(4.2,6,[-2.8,1.9,ce.z1+.9],"Lights/spill0"),r(3.6,6,[ce.x1+.9,1.9,-.9],"Lights/spill1")],this.street=new $i(16777215,26,9,.95,.65,2),this.street.name="Lights/street",this.street.position.copy(n),this.street.target.position.set(n.x-.3,0,n.z),this.vending=r(2.4,3.2,[_t.vending.x+_t.vending.depth+.5,1.3,(_t.vending.z[0]+_t.vending.z[1])/2],"Lights/vending");let s=(l,c,h,d,u)=>{let f=t.track(new Ct({color:16777215,map:u?this.roundTexture:this.stripTexture,transparent:!0,blending:$t,depthWrite:!1})),p=new Fe(h[0],h[1]);p.rotateX(-Math.PI/2);let x=new Ae(p,f);return x.position.set(d[0],le.lot+.006,d[1]),x.renderOrder=1,x.name=`Pool/${l}`,this.pools.push(x),this.poolMaterials.push({material:f,key:l,level:c}),x},o=(Ht.x0+Ht.x1)/2,a=[s("spillLight",.5,[ce.x1-ce.frontPillarEnd+.6,2],[(ce.frontPillarEnd+ce.x1)/2,ce.z1+1],!1),s("spillLight",.42,[2.2,1.7],[o,ce.z1+.95],!0),s("spillLight",.42,[3.6,1.6],[ce.x1+.85,(ce.rightGlassEnd+ce.z1)/2],!1),s("streetLight",.55,[3.4,3.4],[n.x-.3,n.z],!0),s("vendingLight",.32,[1.4,2.4],[_t.vending.x+_t.vending.depth+.6,(_t.vending.z[0]+_t.vending.z[1])/2],!0)];a[2].rotation.y=Math.PI/2,a[3].position.y=le.road+.016,this.group.add(...this.interior,...this.spill,this.street,this.street.target,this.vending,...a),this.sync()}blend;group=new nt;interior;spill;street;vending;pools=[];poolMaterials=[];levels={interior:1,street:1,pools:1};stripTexture=cx(!1);roundTexture=cx(!0);setLevels(e){e.interior===this.levels.interior&&e.street===this.levels.street&&e.pools===this.levels.pools||(this.levels=e,this.sync())}sync(){let{interior:e,street:t,pools:n}=this.levels;this.interior.forEach((r,s)=>{r.color.copy(this.blend.get("interiorLight")),r.intensity=(s===0?9:8)*e}),this.spill.forEach((r,s)=>{r.color.copy(this.blend.get("spillLight")),r.intensity=(s===0?4.2:3.6)*e}),this.street.color.copy(this.blend.get("streetLight")),this.street.intensity=26*t,this.vending.color.copy(this.blend.get("vendingLight")),this.poolMaterials.forEach(({material:r,key:s,level:o})=>{let a=(s==="streetLight"?t:s==="spillLight"?e:1)*n;r.color.copy(this.blend.get(s)).multiplyScalar(o*a)})}dispose(){this.pools.forEach(e=>e.geometry.dispose()),this.stripTexture.dispose(),this.roundTexture.dispose()}};var Rf=i=>{let e=Gn(`machi:${i}`),t=(n,r)=>n+(r-n)*e();return{bikeSlot:e()<.5?0:1,secondBike:e()<.45,bikeYaw:t(-.12,.12),umbrellaInStand:e()<.75,openUmbrella:e()<.35,posterLayout:Math.floor(e()*3),windYaw:t(-.6,.6),windSlant:t(.06,.2),puddleOffset:[t(-40,40),t(-40,40)],puddleAmount:t(.45,.75),doorPhase:t(0,1),doorInterval:t(22,40),fanSpeed:t(1.6,3.2),shelfSeed:Math.floor(e()*4294967295)}};var Ww=/[\u4e00-\u9fa5\u3040-\u30ff\uac00-\ud7af]/,Xw=i=>Ww.test(i),hx=i=>i.toLowerCase().replace(/[^\w]/g,""),Yw=i=>{if(!i||typeof i!="object"||!("word"in i))return"";let e=i.word;return typeof e=="string"?e.trim():""},Kw=i=>{if(!i||typeof i!="object"||!("color"in i))return"";let e=i.color;return typeof e=="string"?e:""},qw=(i,e)=>i.startOffset<e.endOffset&&e.startOffset<i.endOffset,Zw=i=>{let e=[];return[...i].sort((n,r)=>r.priority-n.priority||n.startOffset-r.startOffset||n.endOffset-r.endOffset).forEach(n=>{e.some(r=>qw(r,n))||e.push(n)}),e.sort((n,r)=>n.startOffset-r.startOffset||n.endOffset-r.endOffset)},Oo=(i,e=!0)=>!e||!i||i.length===0?[]:i.flatMap(t=>{let n=Yw(t);if(!n)return[];let r=Kw(t);if(!r)return[];if(Xw(n))return[{color:r,cjkPhrases:[n],englishWords:[],priority:n.length}];let s=n.split(/\s+/).map(hx).filter(Boolean);return s.length===0?[]:[{color:r,cjkPhrases:[],englishWords:s,priority:Math.max(...s.map(o=>o.length))}]}),ux=(i,e)=>{if(!i||e.length===0)return[];let t=[],n=new Map;if(e.forEach(r=>{r.cjkPhrases.forEach(s=>{let o=0;for(;o<i.length;){let a=i.indexOf(s,o);if(a<0)break;t.push({startOffset:a,endOffset:a+s.length,color:r.color,priority:r.priority}),o=a+Math.max(s.length,1)}}),r.englishWords.forEach(s=>{let o=n.get(s);(!o||r.priority>o.priority)&&n.set(s,{color:r.color,priority:r.priority})})}),n.size>0){let r=/\w+/g,s;for(;(s=r.exec(i))!==null;){let o=n.get(hx(s[0]));o&&t.push({startOffset:s.index,endOffset:s.index+s[0].length,color:o.color,priority:o.priority})}}return Zw(t)};var Qa={width:4096,height:96},jw=`
varying vec2 vUv;
void main() {
    vUv = uv;
    gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0);
}
`,Jw=`
uniform sampler2D uMap;
uniform vec3 uLed;
uniform float uScroll;
uniform float uUsed;
uniform float uWindow;
uniform float uDots;
uniform float uAspect;
uniform float uBright;
varying vec2 vUv;
void main() {
    vec2 grid = vec2(floor(uDots * uAspect), uDots);
    vec2 cell = floor(vUv * grid);
    vec2 f = fract(vUv * grid) - 0.5;
    vec2 sampleUv = (cell + 0.5) / grid;
    float u = fract(uScroll + sampleUv.x * uWindow) * uUsed;
    float a = texture2D(uMap, vec2(u, sampleUv.y)).r;
    float dotMask = 1.0 - smoothstep(0.28, 0.42, length(f));
    vec3 off = vec3(0.025, 0.022, 0.03);
    vec3 color = mix(off, mix(uLed * 0.08, uLed * 2.2, a) * uBright, dotMask);
    gl_FragColor = vec4(color, 1.0);
    #include <tonemapping_fragment>
    #include <colorspace_fragment>
}
`,ns=class{constructor(e,t,n,r,s=18,o="led"){this.blend=t;this.width=n;this.height=r;this.colorKey=o;this.texture=new Qt(this.canvas),this.texture.colorSpace=In,this.texture.wrapS=Ti,this.material=e.track(new at({vertexShader:jw,fragmentShader:Jw,uniforms:{uMap:{value:this.texture},uLed:{value:new re},uScroll:{value:0},uUsed:{value:1},uWindow:{value:.3},uDots:{value:s},uAspect:{value:n/r},uBright:{value:1}}})),this.material.name="machi:led"}blend;width;height;colorKey;material;canvas=$n(Qa.width,Qa.height);texture;geometries=[];text="";scroll=0;createFace(e,t,n){let r=new Fe(this.width,this.height);this.geometries.push(r);let s=new Ae(r,this.material);return s.name=n,s.position.copy(e),s.rotation.y=t,s}setText(e,t){if(e===this.text)return;this.text=e;let n=Xg(this.canvas,t,e);this.texture.needsUpdate=!0;let r=this.material.uniforms;r.uUsed.value=n/Qa.width;let s=r.uDots.value,o=r.uAspect.value;r.uWindow.value=Math.min(4,Math.floor(s*o)*(Qa.height/s)/Math.max(1,n))}invalidate(){this.text=""}get hasText(){return this.text!==""}update(e){let t=(e.staticMode?0:70)*e.speed,n=this.material.uniforms.uUsed.value*Qa.width;this.scroll=(this.scroll+e.delta*t/Math.max(1,n))%1,this.material.uniforms.uScroll.value=this.scroll,this.material.uniforms.uLed.value.copy(this.blend.get(this.colorKey)),this.material.uniforms.uBright.value=.9+.2*e.audio}dispose(){this.texture.dispose(),this.geometries.forEach(e=>e.dispose())}};var Qw=3,$w=.56,dx=1.22,e2=[1,.94,.84],t2=/[\p{Script=Han}\p{Script=Hiragana}\p{Script=Katakana}\p{Script=Hangul}]/u,n2=/^[，。、！？；：,.!?;:」』）)\]】〉》…~～ー]+$/u,i2=i=>{let e=nx(i),t=[],n=null,r=0;return e.forEach(s=>{let o={text:s.char,offset:r,startTime:s.startTime,endTime:s.endTime};r+=s.char.length;let a=/^\s+$/u.test(s.char),l=t2.test(s.char);if(n2.test(s.char)&&t.length>0&&!n){t[t.length-1].glyphs.push(o);return}if(l){n&&t.push(n),n=null,t.push({glyphs:[o]});return}n||(n={glyphs:[]}),n.glyphs.push(o),a&&(t.push(n),n=null)}),n&&t.push(n),t.filter(s=>s.glyphs.length>0)},r2=i=>i.glyphs.map(e=>e.text).join(""),$a=(i,e)=>e(i.map(r2).join("").trimEnd()),s2=(i,e,t)=>{if(e<=1||i.length<=1)return[i];let r=$a(i,t)/e,s=[],o=[];return i.forEach((a,l)=>{let c=e-s.length,h=i.length-l,d=[...o,a];if(o.length>0&&c>1&&$a(d,t)>r*1.04&&h>=c-1){let u=$a(o,t),f=$a(d,t);if(Math.abs(f-r)<Math.abs(u-r)&&h>c-1){s.push(d),o=[];return}s.push(o),o=[a];return}o=d}),o.length>0&&s.push(o),s},fx=(i,e,t)=>{let n=i2(i),r=e.width*(1-e.paddingX*2),s=null;for(let o=1;o<=Qw&&!(o>n.length);o+=1){let a=s2(n,o,t),l=Math.max(1,...a.map(f=>$a(f,t))),c=r/l*e.referencePx,h=o===1?e.height*$w:e.height*.86/(a.length*dx),d=Math.min(c,h),u=d*e2[a.length-1];(!s||u>s.score)&&(s={rows:a,fontPx:d,score:u})}return s?o2(s.rows,s.fontPx,e,t):{fontPx:e.height*.4,rows:[],width:e.width,height:e.height}},o2=(i,e,t,n)=>{let r=e/t.referencePx,s=e*dx,o=s*i.length,a=t.height/2-o/2+s/2;return{fontPx:e,width:t.width,height:t.height,rows:i.map((l,c)=>{let h=l.flatMap(m=>m.glyphs),d=h.map(m=>m.text).join(""),u=n(d.trimEnd())*r,f=(t.width-u)/2,p="",x=h.map(m=>{let y=f+n(p)*r;p+=m.text;let S=f+n(p)*r;return{...m,length:m.text.length,x0:y,x1:S}}),g=a+c*s;return{glyphs:x,fontPx:e,centerY:g,top:g-s/2,bottom:g+s/2}})}},px=(i,e,t,n)=>{let r=t.width*(1-t.paddingX*2),s=Math.min(t.height*(e?.4:.5),r/Math.max(1,n(i))*t.referencePx),o=e?Math.min(s*.52,r/Math.max(1,n(e))*t.referencePx):0,a=[],l=s*1.15+(e?o*1.4:0),c=t.height/2-l/2,h=(d,u)=>{let f=u/t.referencePx,p=n(d)*f,x=(t.width-p)/2,g=u*(a.length===0?1.15:1.4),m=c+g/2;a.push({glyphs:[{text:d,offset:0,length:d.length,x0:x,x1:x+p,startTime:-1/0,endTime:-1/0}],fontPx:u,centerY:m,top:c,bottom:c+g}),c+=g};return h(i,s),e&&h(e,o),{fontPx:s,rows:a,width:t.width,height:t.height}},mx=(i,e)=>i.rows.map(t=>{let n=t.glyphs[0]?.x0??0;for(let r of t.glyphs){if(e>=r.endTime){n=r.x1;continue}if(e>r.startTime){let s=Math.max(.001,r.endTime-r.startTime);n=r.x0+(r.x1-r.x0)*Math.min(1,(e-r.startTime)/s)}break}return n});var Cf=1280,Uo=.3,gx=150,Pf={dark:.95,light:.8},a2=3,l2=`
varying vec2 vUv;
varying vec3 vViewNormal;
void main() {
    vUv = uv;
    vViewNormal = normalize(normalMatrix * normal);
    gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0);
}
`,c2=`
uniform sampler2D uMap;
uniform vec3 uBase;
uniform float uBright;
uniform float uLitGain;
uniform float uUnlitGain;
uniform vec3 uRowBottom;
uniform vec3 uReveal;
uniform float uSoft;
uniform vec2 uCells;
uniform float uTime;
uniform float uGlitch;
uniform float uPeak;
uniform vec3 uSheen;
uniform vec4 uSwellAt;
uniform vec4 uSwellAmp;
varying vec2 vUv;
varying vec3 vViewNormal;
float bHash(float n) { return fract(sin(n * 127.1) * 43758.5453); }
void main() {
    // \u6362\u884C\u65F6\u7684\u4FE1\u53F7\u5207\u6362\uFF1A\u51E0\u6761\u6A2A\u5E26\u9519\u5F00\u3001\u8272\u6563\u53D8\u5927\u3001\u4EAE\u5EA6\u6389\u4E00\u4E0B\u3002
    vec2 uv = vUv;
    float tear = bHash(floor(vUv.y * 22.0) + floor(uTime * 24.0) * 7.0);
    uv.x += (tear - 0.5) * 0.08 * uGlitch * step(0.62, tear);
    // \u50CF\u7D20\u683C\uFF1A\u8D34\u56FE\u6309\u539F\u5206\u8FA8\u7387\u53D6\uFF08\u5B57\u4E0D\u7CCA\uFF09\uFF0C\u70B9\u4EAE\u7684\u8FB9\u754C\u5BF9\u9F50\u5230\u683C\uFF1B\u683C\u5B50\u5C0F\u5230\u7EA6 2.5 \u4E2A\u5C4F\u5E55\u50CF\u7D20\u4EE5\u4E0B\u5C31\u628A\u7F51\u683C\u6DE1\u6389\uFF0C\u514D\u5F97\u51FA\u6469\u5C14\u7EB9\u3002
    vec2 cellUv = vUv * uCells;
    vec2 perPixel = fwidth(cellUv);
    float grid = 1.0 - smoothstep(0.3, 0.55, max(perPixel.x, perPixel.y));
    float y = 1.0 - vUv.y;
    float split = 0.0008 + 0.006 * uGlitch;
    vec4 unlit = texture2D(uMap, vec2(uv.x, 0.5 + uv.y * 0.5));
    vec4 litR = texture2D(uMap, vec2(uv.x + split, uv.y * 0.5));
    vec4 litG = texture2D(uMap, vec2(uv.x, uv.y * 0.5));
    vec4 litB = texture2D(uMap, vec2(uv.x - split, uv.y * 0.5));
    float reveal = y < uRowBottom.x ? uReveal.x : (y < uRowBottom.y ? uReveal.y : uReveal.z);
    float snapped = (floor(vUv.x * uCells.x) + 0.5) / uCells.x;
    float on = 1.0 - smoothstep(reveal - uSoft, reveal + uSoft, mix(vUv.x, snapped, grid));
    // \u5C4F\u5E55\u7684\u5E95\uFF1A\u8FB9\u7F18\u4E00\u5708\u7565\u6697\uFF08\u50CF\u7D20\u8001\u5316 / \u8FB9\u6846\u9634\u5F71\uFF09\u3002
    float edge = smoothstep(0.0, 0.03, vUv.x) * smoothstep(1.0, 0.97, vUv.x) * smoothstep(0.0, 0.06, vUv.y) * smoothstep(1.0, 0.94, vUv.y);
    vec3 base = uBase * (0.92 + 0.08 * smoothstep(1.0, 0.0, y)) * (0.8 + 0.2 * edge);
    vec3 color = mix(base, unlit.rgb * uUnlitGain, unlit.a);
    color = mix(color, vec3(litR.r, litG.g, litB.b) * uLitGain, vec3(litR.a, litG.a, litB.a) * on);
    // \u50CF\u7D20\u4E4B\u95F4\u7684\u9ED1\u7F1D\u4E0E RGB \u5B50\u50CF\u7D20\u6761\uFF08\u6309\u683C\u7684\u53EF\u89C1\u5EA6\u6DE1\u5165\u6DE1\u51FA\uFF09\uFF0C\u5E73\u5747\u4EAE\u5EA6\u4E0D\u53D8\u3002
    vec2 f = fract(cellUv) - 0.5;
    float gap = smoothstep(0.5, 0.38, abs(f.x)) * smoothstep(0.5, 0.36, abs(f.y));
    vec3 stripe = clamp(1.6 - abs(vec3(fract(cellUv.x) * 3.0) - vec3(0.5, 1.5, 2.5)) * 1.1, 0.0, 1.0) * 2.0;
    vec3 mask = gap * mix(vec3(1.0), stripe, 0.35) / 0.78;
    color *= mix(vec3(1.0), mask, grid * 0.8);
    // \u6162\u6162\u5F80\u4E0B\u8D70\u7684\u5237\u65B0\u5E26\uFF0C\u5207\u6362\u65F6\u7684\u96EA\u82B1\u70B9\u3002
    float roll = fract(vUv.y + uTime * 0.07);
    color *= (1.0 + 0.045 * exp(-pow((roll - 0.5) * 9.0, 2.0))) * (1.0 - 0.3 * uGlitch);
    color += (bHash(dot(floor(cellUv), vec2(1.0, 157.0)) + floor(uTime * 30.0)) - 0.5) * 0.12 * uGlitch;
    color = max(color * uBright, 0.0);
    // \u5927\u5C4F\u95EA\u62CD\uFF1A\u51E0\u5904\u5BBD\u7684\u4EAE\u6591\uFF08\u6574\u5757\u4E5F\u5E26\u4E00\u70B9\uFF09\uFF0C\u53E0\u8D77\u6765\u6309 1 - e^-x \u6536\u4F4F\uFF0C\u519B\u9F13\u518D\u5BC6\u4E5F\u4E0D\u8FC7\u4EAE\uFF1B\u5B57\u548C\u5E95\u8272\u4E00\u8D77\u63D0\u4EAE\u3002
    vec4 swellDx = vec4(vUv.x) - uSwellAt;
    float swell = 1.0 - exp(-dot(uSwellAmp, 0.2 + 0.8 * exp(-swellDx * swellDx * 10.0)));
    color = color * (1.0 + 0.85 * swell) + uBase * 0.5 * swell;
    // \u6700\u4EAE\u7684\u901A\u9053\u538B\u5230 uPeak\uFF08\u4FDD\u8272\u76F8\uFF09\uFF1A\u5B57\u6E05\u695A\uFF0C\u4E0D\u88AB bloom \u6655\u5F00\u3002
    float peak = max(max(color.r, color.g), color.b);
    color *= min(1.0, (uPeak + 0.55 * swell) / max(peak, 1e-4));
    // \u9762\u677F\u73BB\u7483\uFF1A\u4E00\u70B9\u5929\u5149\u53CD\u5C04\uFF0C\u4FA7\u7740\u770B\u66F4\u660E\u663E\uFF0C\u518D\u52A0\u4E00\u9053\u659C\u7684\u67D4\u5149\u3002
    float fresnel = pow(1.0 - clamp(vViewNormal.z, 0.0, 1.0), 3.0);
    float glare = smoothstep(0.22, 0.0, abs(vUv.x * 0.7 + vUv.y * 0.9 - 1.05));
    color += uSheen * (0.035 + 0.22 * fresnel + 0.05 * glare);
    gl_FragColor = vec4(color, 1.0);
    #include <tonemapping_fragment>
    #include <colorspace_fragment>
}
`,is=class{constructor(e,t,n,r){this.blend=t;this.width=n;this.height=r;let s=Math.round(Cf*(r/n));this.box={width:Cf,height:s,paddingX:.05,referencePx:_f},this.pool=Array.from({length:a2},()=>{let o=$n(Cf,s*2),a=new Qt(o);return a.colorSpace=Gt,a.anisotropy=8,{canvas:o,texture:a,key:"",layout:null,usedAt:0}}),this.material=e.track(new at({vertexShader:l2,fragmentShader:c2,uniforms:{uMap:{value:this.pool[0].texture},uBase:{value:new re},uBright:{value:1},uLitGain:{value:1.25},uUnlitGain:{value:.9},uRowBottom:{value:new _(1,1,1)},uReveal:{value:new _(0,0,0)},uSoft:{value:.004},uCells:{value:new Y(gx,Math.round(gx*r/n))},uTime:{value:0},uGlitch:{value:0},uPeak:{value:Pf.dark},uSheen:{value:new re},uSwellAt:{value:new qe(.5,.5,.5,.5)},uSwellAmp:{value:new qe}}})),this.material.name="machi:lyricScreen"}blend;width;height;material;pool;slot=null;pendingSlot=null;switchElapsed=Uo;target=null;box;content=null;lines=[];chorusGlow=0;geometries=[];createFace(e,t,n){let r=new Fe(this.width,this.height);this.geometries.push(r);let s=new Ae(r,this.material);return s.name=n,s.position.copy(e),s.rotation.y=t,s}setContent(e){this.content=e,this.pool.forEach(n=>{n.key=""});let t=this.target;this.target=null,t&&this.show(t,this.lines,!0)}slotKey(e,t){return e.kind==="line"&&t?`line:${e.index}`:"card"}prepare(e,t,n){let r=this.content;if(!r)return null;let s=this.slotKey(e,n),o=this.pool.find(u=>u.key===s);if(o)return o.usedAt=performance.now(),o;let a=this.pool.filter(u=>u!==this.slot&&u!==this.pendingSlot).sort((u,f)=>u.usedAt-f.usedAt)[0];if(!a)return null;let l=e.kind==="line"?t[e.index]:void 0,c=!l||!n,h=c?px(r.cardTitle,r.cardSubtitle,this.box,r.measure):fx(l,this.box,r.measure),d=c?[]:ux(l.fullText,r.matchers);return Wg(a.canvas,{layout:h,font:r.font,unlit:r.palette.boardUnlit,lit:r.palette.boardLit,keywordRanges:d,card:c}),a.texture.needsUpdate=!0,a.key=s,a.layout=h,a.usedAt=performance.now(),a}show(e,t,n,r=!0){this.lines=t;let s=this.target&&this.slotKey(this.target,r)===this.slotKey(e,r);this.target=e;let o=this.prepare(e,t,r);o&&(s&&this.slot===o||(n||!this.slot?(this.apply(o),this.switchElapsed=Uo,this.pendingSlot=null):(this.pendingSlot=o,this.switchElapsed=0)))}preheat(e,t,n){let r=this.slotKey(e,n);this.pool.some(s=>s.key===r)||this.prepare(e,t,n)}apply(e){this.slot=e,this.material.uniforms.uMap.value=e.texture;let t=e.layout,n=[1,1,1];t&&t.rows.forEach((r,s)=>{s<3&&(n[s]=s===t.rows.length-1?1:r.bottom/t.height)}),this.material.uniforms.uRowBottom.value.set(n[0],n[1],n[2])}update(e){let t=this.content;if(!t)return;let n=t.palette,r=0;if(this.switchElapsed<Uo){this.switchElapsed+=e.staticMode?Uo:Math.max(e.delta,1/120);let l=Math.min(1,this.switchElapsed/Uo);l>=.45&&this.pendingSlot&&(this.apply(this.pendingSlot),this.pendingSlot=null),r=l>=1?0:Math.sin(Math.PI*l)**.7}this.chorusGlow+=(e.chorus-this.chorusGlow)*(1-Math.exp(-e.delta*3));let s=this.slot?.layout,o=s?mx(s,e.songTime):[];this.material.uniforms.uReveal.value.set((o[0]??0)/this.box.width,(o[1]??0)/this.box.width,(o[2]??0)/this.box.width);let a=this.material.uniforms;a.uBase.value.copy(this.blend.get("boardBase")).multiplyScalar(n.boardIsLight?.98:1),a.uLitGain.value=n.boardIsLight?1:1.25+.2*this.chorusGlow,a.uUnlitGain.value=n.boardIsLight?1:.9,a.uBright.value=1+.05*e.audio+.06*this.chorusGlow,a.uPeak.value=n.boardIsLight?Pf.light:Pf.dark,a.uGlitch.value=r,a.uTime.value=e.ambientTime,a.uSheen.value.copy(this.blend.get("moon")).multiplyScalar(.35),a.uSwellAt.value.fromArray(e.beat.swellAt),a.uSwellAmp.value.fromArray(e.beat.swellAmp)}get chorus(){return this.chorusGlow}get busy(){return this.switchElapsed<Uo}dispose(){this.pool.forEach(e=>e.texture.dispose()),this.geometries.forEach(e=>e.dispose())}};var xx=(i,e)=>{let t=Mn(i),{width:n,height:r}=i;t.fillStyle=e.base,t.fillRect(0,0,n,r);let s=r*.86,o=r*.3,a=(r-s)/2;t.fillStyle=e.brand[0],t.beginPath(),t.arc(o+s/2,a+s/2,s/2,0,Math.PI*2),t.fill(),Mi(t,e.icon,e.fallbacks,o+s*.2,a+s*.2,s*.6,"#ffffff",2.4);let l=r*1.5,c=o+s+r*.35,h=n-l-r*.3;t.textBaseline="middle",t.textAlign="left",t.fillStyle=e.text,jt(t,e.font,e.title,h-c,r*.6),t.fillText(e.title,c,r*.53),t.fillStyle=e.brand[2],t.beginPath(),t.roundRect(n-l-r*.15,r*.18,l,r*.64,r*.12),t.fill(),t.fillStyle="#ffffff",t.textAlign="center",jt(t,{...e.font,weight:800},"24H",l*.8,r*.42),t.fillText("24H",n-l/2-r*.15,r*.52)},vx=(i,e)=>{let t=Mn(i),{width:n,height:r}=i;t.fillStyle=e.base,t.fillRect(0,0,n,r),t.fillStyle=e.brand[0],t.fillRect(0,0,n,r*.58),t.fillStyle=e.brand[2],t.fillRect(0,r*.58,n,r*.05);let s=r*.44;Mi(t,e.icon,e.fallbacks,(n-s)/2,r*.07,s,"#ffffff",2.6),t.fillStyle=e.brand[2],t.textAlign="center",t.textBaseline="middle",jt(t,{...e.font,weight:800},"24",n*.5,r*.26),t.fillText("24",n*.32,r*.8),t.fillStyle="#2a2f3a",jt(t,e.font,"HOURS",n*.36,r*.12),t.fillText("HOURS",n*.66,r*.8)},Lf=(i,e)=>{let t=Mn(i),{width:n,height:r}=i;t.fillStyle=e.background,t.fillRect(0,0,n,r),t.strokeStyle=e.ink,t.globalAlpha=.18,t.lineWidth=n*.02,t.strokeRect(n*.05,n*.05,n*.9,r-n*.1),t.globalAlpha=1;let s=n*.5;Mi(t,e.icon,e.fallbacks,(n-s)/2,r*.12,s,e.ink,2.4),t.fillStyle=e.ink,t.textAlign="center",t.textBaseline="middle";let o=jt(t,e.font,e.heading,n*.84,n*.15);Ds(t,e.heading,n*.84,2).forEach((l,c)=>t.fillText(l,n/2,r*.62+c*o*1.15)),t.globalAlpha=.75,jt(t,{...e.font,weight:Math.max(400,e.font.weight-300)},e.body,n*.8,n*.075),t.fillText(e.body,n/2,r*.86),t.globalAlpha=1,t.save(),t.translate(n*.78,r*.07),t.rotate(.22),t.fillStyle=e.accent,t.beginPath(),t.roundRect(-n*.17,-n*.06,n*.34,n*.12,n*.03),t.fill(),t.fillStyle="#ffffff",jt(t,{...e.font,weight:800},e.tag,n*.28,n*.08),t.fillText(e.tag,0,n*.005),t.restore()},yx=(i,e)=>{let t=Mn(i),{width:n,height:r}=i;t.clearRect(0,0,n,r);let s=new Path2D;e.corners.forEach((d,u)=>u===0?s.moveTo(d.x,d.y):s.lineTo(d.x,d.y)),s.closePath(),t.fillStyle=e.brand[0],t.fill(s);let o=e.corners.reduce((d,u)=>d+u.x,0)/e.corners.length,a=e.corners.reduce((d,u)=>d+u.y,0)/e.corners.length,l=d=>{let u=new Path2D;return e.corners.forEach((f,p)=>{let x=o+(f.x-o)*d,g=a+(f.y-a)*d;p===0?u.moveTo(x,g):u.lineTo(x,g)}),u.closePath(),u};t.lineJoin="round",t.strokeStyle=e.brand[1],t.lineWidth=n*.022,t.stroke(l(.86)),t.strokeStyle=e.brand[2],t.lineWidth=n*.014,t.stroke(l(.78));let h=Math.min(...e.corners.map(d=>Math.hypot(d.x-o,d.y-a)))*.62;t.save(),t.translate(o,a),t.rotate(e.rotation),Mi(t,e.icon,e.fallbacks,-h/2,-h/2,h,"#ffffff",2.6),t.restore()},bx=(i,e,t,n)=>{let r=Mn(i),{width:s,height:o}=i;r.clearRect(0,0,s,o);let a=Math.min(s,o)*.7,l=(s-a)/2,c=(o-a)/2;r.shadowColor=n,r.shadowBlur=a*.12,Mi(r,e,t,l,c,a,n,1.6),r.shadowBlur=a*.04,Mi(r,e,t,l,c,a,"#ffffff",.6),r.shadowBlur=0},Mx=(i,e)=>{let t=Mn(i),{width:n,height:r}=i;t.fillStyle="#7a5a3a",t.fillRect(0,0,n,r),t.fillStyle="#1f2a25",t.fillRect(n*.05,n*.05,n*.9,r-n*.1),t.textAlign="center",t.textBaseline="middle",t.fillStyle=e.accent,jt(t,e.font,e.heading,n*.8,n*.09),t.fillText(e.heading,n/2,r*.12),t.fillStyle=e.chalk;let s=jt(t,e.font,e.title,n*.82,n*.15,n*.08);Ds(t,e.title,n*.82,2).forEach((a,l)=>t.fillText(a,n/2,r*.3+l*s*1.2)),t.globalAlpha=.85,t.font=hn({...e.font,weight:Math.max(400,e.font.weight-300)},n*.065),Ds(t,e.note,n*.8,4).forEach((a,l)=>t.fillText(a,n/2,r*.55+l*n*.085)),t.globalAlpha=1,Mi(t,e.icon,e.fallbacks,n*.38,r*.8,n*.24,e.accent,1.8)};var h2=(i,e=4)=>{let t=new Qt(i);return t.colorSpace=Gt,t.anisotropy=e,t},el=(i,e,t,n,r,s)=>{let o=new Ae(new Fe(e,t),i);return o.name=s,o.position.copy(n),o.rotation.y=r,o},hu=class{group=new nt;screen;led;boardTarget=null;statics=[];fascia;pylon;posters;neon;aFrame;roofLogo;roofCorners;content=null;lines=[];constructor(e,t,n){this.group.name="Signs",this.screen=new is(e,t,gt.faceWidth-.14,gt.faceHeight-.12),n.boardFaces.forEach((f,p)=>{this.group.add(this.screen.createFace(f.position,f.rotationY,`Board/face${p}`))});let r=n.fasciaFaces[0];this.fascia=this.staticSign(e,1600,Math.round(1600*r.height/r.width),.78,"basic"),this.group.add(el(this.fascia.material,r.width,r.height,r.position,r.rotationY,"Fascia/front"));let s=n.fasciaFaces[1];this.led=new ns(e,t,s.width,s.height),this.group.add(this.led.createFace(s.position,s.rotationY,"Fascia/led"));let o=n.pylonFaces[0];this.pylon=this.staticSign(e,384,Math.round(384*o.height/o.width),.95,"basic"),n.pylonFaces.forEach((f,p)=>{this.group.add(el(this.pylon.material,f.width,f.height,f.position,f.rotationY,`Pylon/face${p}`))}),this.posters=[0,1].map(f=>{let p=this.staticSign(e,256,364,.95,"basic"),x=new _(-4.05+f*.72,1.62,ce.z1-.075);return this.group.add(el(p.material,.56,.8,x,0,`Poster${f}`)),p}),this.neon=this.staticSign(e,256,256,1.6,"additive"),this.group.add(el(this.neon.material,.86,.86,new _(ce.x1-.1,1.55,-1.95),Math.PI/2,"Neon"));let a=n.boardLid,l=Math.max(...a.shape.map(f=>f.length()))*1.02;this.roofLogo=this.staticSign(e,512,512,1,"toon"),this.roofLogo.texture.repeat.set(1/(2*l),1/(2*l)),this.roofLogo.texture.offset.set(.5,.5),this.roofLogo.material.emissive.setScalar(.32),this.roofLogo.material.emissiveMap=this.roofLogo.texture,this.roofCorners=a.shape.map(f=>({x:(f.x/(2*l)+.5)*512,y:(.5-f.y/(2*l))*512}));let c=new gs(new mi(a.shape));c.rotateX(-Math.PI/2);let h=new Ae(c,this.roofLogo.material);h.name="Board/roofLogo",h.position.set(a.center.x,a.topY+.004,a.center.z),h.receiveShadow=!0,this.group.add(h);let d=n.aFrameFaces[0];this.aFrame=this.staticSign(e,256,Math.round(256*d.height/d.width),1,"toon");let u=el(this.aFrame.material,d.width,d.height,d.position,d.rotationY,"AFrame/face");u.rotateX(-(d.lean??12*Si)),this.group.add(u)}staticSign(e,t,n,r,s){let o=$n(t,n),a=h2(o),l=s==="toon"?e.track(new Pn({map:a,gradientMap:e.gradient})):e.track(new Ct({map:a,transparent:s==="additive",blending:s==="additive"?$t:fr,depthWrite:s!=="additive"}));l instanceof Ct&&l.color.setScalar(r);let c={canvas:o,texture:a,material:l,level:r};return this.statics.push(c),c}setContent(e){this.content=e;let{palette:t,font:n,song:r,fallbacks:s}=e,o=c=>e.icons.length?e.icons[c%e.icons.length]:s[c%s.length],a=r.title||r.album||"KONBINI";xx(this.fascia.canvas,{font:n,title:a,icon:o(0),fallbacks:s,base:t.signBase,text:t.signText,brand:t.brand}),vx(this.pylon.canvas,{font:n,icon:o(0),fallbacks:s,base:t.signBase,brand:t.brand}),Lf(this.posters[0].canvas,{font:n,heading:r.artist||a,body:r.album||"NOW ON SALE",icon:o(1),fallbacks:s,background:t.brand[1],ink:t.brand[0],accent:t.brand[2],tag:"NEW"}),Lf(this.posters[1].canvas,{font:n,heading:e.theme.name&&e.theme.provider==="AI"?e.theme.name:r.album||a,body:"LIMITED",icon:o(2),fallbacks:s,background:t.brand[2],ink:"#ffffff",accent:t.brand[0],tag:"\u9650\u5B9A"}),bx(this.neon.canvas,o(0),s,t.neon),yx(this.roofLogo.canvas,{corners:this.roofCorners,icon:o(0),fallbacks:s,brand:t.brand,rotation:-Math.PI/4});let l=!!e.theme.name&&e.theme.provider==="AI";Mx(this.aFrame.canvas,{font:n,heading:"\u672C\u65E5\u306E\u30C6\u30FC\u30DE",title:l?e.theme.name:a,note:(l?e.theme.description:r.artist)||"",icon:o(1),fallbacks:s,chalk:"#eef1ea",accent:t.brand[0]}),this.statics.forEach(c=>{c.texture.needsUpdate=!0}),this.screen.setContent({palette:t,font:n,measure:Io(n),matchers:Oo(e.theme.wordColors),cardTitle:`\u266A ${r.title||"KONBINI"}`,cardSubtitle:r.artist||r.album||""}),this.led.invalidate()}showBoard(e,t,n,r=!0){this.lines=t,this.boardTarget=e,this.screen.show(e,t,n,r),this.led.invalidate()}preheat(e,t,n){this.screen.preheat(e,t,n)}update(e){let t=this.content;if(!t)return;this.screen.update(e);let n=this.screen.chorus;!this.led.hasText&&this.boardTarget&&this.led.setText(Ph(this.boardTarget,this.lines,t.song,"KONBINI"),t.font),this.led.update({delta:e.delta,staticMode:e.staticMode,speed:1+.5*n,audio:e.audio});let r=n>.5?1:e.flicker,s=1+.08*n+.05*e.audio,{beat:o}=e;this.setLevel(this.fascia,this.fascia.level*s*bo(o,2)),this.setLevel(this.pylon,this.pylon.level*r*s*bo(o,0));let a=e.staticMode?1:.85+.15*Math.sin(e.ambientTime*2.2)+.4*n;this.setLevel(this.neon,this.neon.level*a*kn(o,0))}setLevel(e,t){e.material instanceof Ct&&e.material.color.setScalar(t)}get busy(){return this.screen.busy}dispose(){this.screen.dispose(),this.led.dispose(),this.statics.forEach(e=>e.texture.dispose()),this.group.traverse(e=>{e instanceof Ae&&e.material!==this.screen.material&&e.material!==this.led.material&&e.geometry.dispose()})}};var Tt=(i,e,t)=>new _(i,e,t),u2=(i,e,t)=>{let{width:n,depth:r,height:s}=_t.vending,o=[Me(i.toon("vendingBody"),[n,s,r],[0,0,0],{radius:.05,name:"Body"}),Me(i.toon("darkMetal"),[n+.04,.08,r+.04],[0,0,0],{radius:.02,name:"Plinth"}),Me(i.toon("vendingAccent"),[n-.08,.06,.02],[0,s-.12,r/2],{radius:.01,name:"TopStripe"}),Me(i.toon("darkMetal"),[n-.3,.2,.04],[-.08,.16,r/2-.01],{radius:.02,name:"Dispenser"}),Me(i.toon("metal"),[.18,.42,.03],[n/2-.17,.62,r/2],{radius:.02,name:"CoinPanel"})],a=.86,l=Le(new Fe(n-.12,a),i.glow("vendingGlow"),{name:"Display",castShadow:!1,receiveShadow:!1});l.position.set(0,s-.2-a/2,r/2-.05),o.push(l);let c=new rn(Vt(.05,.022,.02,.006),i.glow("redLamp"),16);c.name="Buttons";let h=new Ve;for(let d=0;d<16;d+=1){let u=Math.floor(d/8);h.makeTranslation(-n/2+.1+d%8*((n-.2)/7),s-.2-(u===0?.42:a+.05),r/2-.02),c.setMatrixAt(d,h)}o.push(c);for(let d=0;d<2;d+=1)for(let u=0;u<8;u+=1)t.push({x:-n/2+.1+u*((n-.2)/7),y:s-.2-a+.08+d*.44,z:r/2-.12,color:(u+d*3)%8});return Pe(e,...o)},Sx=(i,e)=>{let t=i.toon("bike"),n=i.toon("metal"),r=i.toon("rubber"),s=.33,o=[],a=g=>{let m=Le(new gr(s,.028,6,28),r,{name:"Tire"});m.position.set(g,s+.03,0);let y=Le(new gr(s-.03,.01,4,24),n,{name:"Rim"});y.position.copy(m.position);let S=Le(new wt(.03,.03,.09,8),n,{name:"Hub"});S.rotation.x=Math.PI/2,S.position.copy(m.position),o.push(m,y,S);for(let v=0;v<6;v+=1){let A=v*Math.PI/6,T=m.position.clone().add(Tt(Math.cos(A)*(s-.03),Math.sin(A)*(s-.03),0)),R=m.position.clone().add(Tt(-Math.cos(A)*(s-.03),-Math.sin(A)*(s-.03),0));o.push(At(n,T,R,.004,{segments:3,castShadow:!1,name:"Spoke"}))}},l=-.55,c=.58;a(l),a(c);let h=s+.03,d=Tt(-.05,.3,0),u=Tt(-.25,.86,0),f=Tt(.42,.95,0),p=Tt(.48,.66,0);o.push(At(t,d,u,.022,{name:"SeatTube"}),At(t,d,p,.026,{name:"DownTube"}),At(t,p,f,.024,{name:"HeadTube"}),At(t,d,Tt(l,h,.05),.014,{name:"ChainStay"}),At(t,Tt(-.22,.78,0),Tt(l,h,.05),.014,{name:"SeatStay"}),At(n,p,Tt(c,h,0),.016,{name:"Fork"})),o.push(Me(r,[.24,.06,.13],[u.x-.02,u.y,0],{radius:.025,name:"Saddle"})),o.push(At(n,Tt(f.x-.12,f.y+.08,-.26),Tt(f.x-.12,f.y+.08,.26),.014,{name:"Handlebar"})),o.push(At(n,f,Tt(f.x-.1,f.y+.08,0),.016,{name:"Stem"})),o.push(Me(t,[.42,.09,.025],[-.28,.28,.07],{radius:.02,name:"ChainGuard"})),o.push(Me(n,[.38,.02,.2],[l-.02,h+.36,0],{radius:.006,name:"Carrier"})),o.push(Me(n,[.32,.22,.3],[c+.04,.82,0],{radius:.02,name:"Basket"})),o.push(At(n,Tt(l+.1,h-.05,.04),Tt(l+.25,.01,.14),.01,{name:"Kickstand"}));let x=Pe(e,...o);return x.rotation.x=-4*Si,x},Ex=(i,e,t)=>{let n=i.toon("acUnit"),r=i.toon("darkMetal"),s=[Me(n,[.82,.62,.3],[0,.04,0],{radius:.04,name:"Body"}),Me(r,[.86,.04,.34],[0,0,0],{radius:.01,name:"Feet"})],o=Le(new wt(.22,.22,.02,20),r,{name:"Grille"});o.rotation.x=Math.PI/2,o.position.set(-.12,.36,.15),s.push(o);let a=[];for(let c=0;c<3;c+=1){let h=Le(Vt(.18,.07,.01,.004),i.toon("metal"),{name:"Blade",castShadow:!1});h.position.set(Math.cos(c*2*Math.PI/3)*.09,Math.sin(c*2*Math.PI/3)*.09,0),h.rotation.z=c*2*Math.PI/3,a.push(h)}let l=Pe("Fan",...a);return l.position.set(-.12,.36,.165),l.userData.dynamic=!0,t.push(l),s.push(l),s.push(Me(r,[.04,.3,.04],[.32,.1,-.14],{radius:.01,name:"Pipe"})),Pe(e,...s)},d2=i=>{let{x:e,z:t,height:n,arm:r}=_t.streetLamp,s=i.toon("metal"),o=[pt(s,.085,n,[0,le.lot,0],{radiusTop:.055,segments:10,name:"Pole"}),pt(i.toon("darkMetal"),.12,.3,[0,le.lot,0],{segments:10,name:"Foot"}),At(s,Tt(0,le.lot+n-.15,0),Tt(-r*.55,le.lot+n+.12,0),.04,{name:"Arm"}),At(s,Tt(-r*.55,le.lot+n+.12,0),Tt(-r,le.lot+n+.08,0),.04,{name:"Arm"}),Me(i.toon("darkMetal"),[.56,.1,.24],[-r-.12,le.lot+n,0],{radius:.04,name:"Head"})],a=Le(new Fe(.46,.16),i.glow("lampHead"),{name:"Lens",castShadow:!1,receiveShadow:!1});a.rotation.x=Math.PI/2,a.position.set(-r-.12,le.lot+n-.003,0),o.push(a);let l=Pe("StreetLamp",...o);return l.position.set(e,0,t),{group:l,head:Tt(e-r-.12,le.lot+n-.02,t)}},f2=i=>{let{x:e,z:t,height:n}=_t.utilityPole,r=le.lot+n,s=[pt(i.toon("pole"),.15,n,[e,le.lot,t],{radiusTop:.11,segments:14,name:"Pole"}),pt(i.toon("caution"),.165,1.6,[e,le.lot,t],{segments:14,name:"Guard"}),pt(i.toon("acUnit"),.2,.62,[e+.32,r-2.2,t],{segments:12,name:"Transformer"}),At(i.toon("darkMetal"),Tt(e,r-1.9,t),Tt(e+.32,r-1.9,t),.03,{name:"TransformerBracket"})],o=[],a=[];[r-.7,r-.25].forEach((c,h)=>{let d=h===0?.9:1.2;s.push(B(i.toon("darkMetal"),e-d/2,e+d/2,c-.05,c+.05,t-.06,t+.06,{radius:.015,name:"Crossarm"})),[-d/2+.08,0,d/2-.08].forEach(u=>{u===0&&h===1||o.push(Tt(e+u,c+.05,t))})}),o.forEach(c=>{s.push(pt(i.toon("white"),.04,.1,[c.x,c.y,c.z],{radiusTop:.025,segments:8,name:"Insulator"})),a.push(c.clone().setY(c.y+.09))});let l=i.toon("wire");return a.forEach((c,h)=>{let d=Tt(c.x+(h-2)*.03,c.y-.3,-Di.half),u=Tt(c.x+(h-2)*.03,c.y-.2,Di.half);s.push(br(l,c,d,.55+h*.04)),s.push(br(l,c,u,.35+h*.03))}),s.push(br(l,Tt(e+.1,r-2.6,t),Tt(ce.x0+.1,ce.parapetTop-.1,ce.z1-.1),.35,.01)),s.push(Me(i.toon("brand2"),[.03,.42,.14],[e+.15,le.lot+1.9,t],{radius:.01,name:"AddressPlate"})),Pe("UtilityPole",...s)},p2=i=>{let{x:e,z:t,height:n}=_t.pylon,r={w:1.35,h:1.25,d:.32},s=45*Si,o=[Me(i.toon("darkMetal"),[.12,n-r.h,.12],[-.42,le.lot,0],{radius:.02,name:"Post"}),Me(i.toon("darkMetal"),[.12,n-r.h,.12],[.42,le.lot,0],{radius:.02,name:"Post"}),Me(i.toon("signBase"),[r.w,r.h,r.d],[0,le.lot+n-r.h,0],{radius:.05,name:"Box"}),Me(i.toon("brand0"),[r.w+.04,.1,r.d+.04],[0,le.lot+n-.04,0],{radius:.03,name:"Cap"}),Me(i.toon("brand2"),[r.w+.02,.07,r.d+.02],[0,le.lot+n-r.h,0],{radius:.02,name:"Base"}),Me(i.toon("concrete"),[1,.18,.4],[0,le.lot,0],{radius:.03,name:"Footing"})],a=Pe("Pylon",...o);a.position.set(e,0,t),a.rotation.y=s;let l=Tt(e,le.lot+n-r.h/2-.02,t),c=Tt(Math.sin(s),0,Math.cos(s)),h=[0,Math.PI].map(d=>({position:l.clone().addScaledVector(c,(d===0?1:-1)*(r.d/2+.006)),rotationY:s+d,width:r.w-.12,height:r.h-.22}));return{group:a,faces:h}},m2=i=>{let{x:e,z:t,height:n}=_t.curveMirror,r=i.toon("mirrorPole"),s=[pt(r,.035,n,[0,le.lot,0],{segments:8,name:"Pole"}),At(r,Tt(0,le.lot+n-.1,0),Tt(.2,le.lot+n-.1,-.14),.025,{name:"Bracket"})],o=Le(new gr(.3,.035,6,24),r,{name:"Rim"}),a=Le(new ca(.29,24),i.toon("metal"),{name:"Mirror",castShadow:!1});[o,a].forEach(c=>{c.position.set(.26,le.lot+n-.1,-.18),c.rotation.y=125*Si,c.rotateX(-12*Si),s.push(c)});let l=Pe("CurveMirror",...s);return l.position.set(e,0,t),l},g2=i=>{let{x:e,z:t,height:n}=_t.stopSign,r=new mi,s=.36;for(let d=0;d<3;d+=1){let u=-Math.PI/2+d*2*Math.PI/3,f=Math.cos(u)*s,p=Math.sin(u)*s;d===0?r.moveTo(f,p):r.lineTo(f,p)}r.closePath();let o=new mr(r,{depth:.02,bevelEnabled:!0,bevelSize:.03,bevelThickness:.01,bevelSegments:1}),a=[pt(i.toon("metal"),.03,n,[0,le.lot,0],{segments:8,name:"Pole"})],l=Le(o,i.toon("white"),{name:"Rim"});l.position.set(0,le.lot+n-.15,.03);let c=Le(new gs(r),i.toon("stopRed"),{name:"Face"});c.scale.setScalar(.86),c.position.set(0,le.lot+n-.15-.012,.08),a.push(l,c);let h=Pe("StopSign",...a);return h.position.set(e,0,t),h.rotation.y=60*Si,h},x2=i=>{let{x:e,z:t}=_t.trash,r=["brand0","brand2","trim"].flatMap((o,a)=>[Me(i.toon("acUnit"),[.34,.82,.36],[(a-1)*.37,le.lot,0],{radius:.03,name:"Bin"}),Me(i.toon(o),[.36,.08,.38],[(a-1)*.37,le.lot+.82,0],{radius:.03,name:"Lid"})]),s=Pe("TrashBins",...r);return s.position.set(e,0,t),s},v2=(i,e)=>{let{x:t,z:n}=_t.umbrellaStand,r=i.toon("umbrella"),s=[Me(i.toon("metal"),[.36,.5,.22],[0,le.lot,0],{radius:.02,name:"Stand"})];e.umbrellaInStand&&[-.09,.04,.11].forEach((l,c)=>{let h=Le(new Nr(.05,.72,8),c===1?i.toon("trim"):r,{name:"Closed"});h.position.set(l,le.lot+.4,(c-1)*.04),h.rotation.z=(c-1)*.12,h.rotation.x=Math.PI,s.push(h)});let o=Pe("UmbrellaStand",...s);o.position.set(t,0,n);let a=[o];if(e.openUmbrella){let l=Le(new Nr(.48,.28,8,1,!0),r,{name:"Canopy"});l.material=r;let c=At(i.toon("darkMetal"),Tt(0,.14,0),Tt(0,-.45,0),.01,{name:"Shaft"}),h=Pe("OpenUmbrella",l,c);h.position.set(t-.75,le.lot+.32,n+.55),h.rotation.set(.9,.6,.4),a.push(h)}return a},y2=i=>{let{x:e,z:t}=_t.aFrame,n=12*Si,r={w:.56,h:.82},s=30*Si,o=[];[1,-1].forEach(h=>{let d=Le(Vt(r.w,r.h,.03,.012),i.toon("darkMetal"),{name:"Panel"});d.position.set(0,le.lot+Math.cos(n)*r.h/2,h*Math.sin(n)*r.h/2),d.rotation.x=h*-n,o.push(d)});let a=Pe("AFrame",...o);a.position.set(e,0,t),a.rotation.y=s;let l=Tt(Math.sin(s),0,Math.cos(s)),c=Tt(e,le.lot+Math.cos(n)*r.h/2,t).addScaledVector(l,Math.sin(n)*r.h/2+.02);return{group:a,faces:[{position:c,rotationY:s,width:r.w-.06,height:r.h-.08,lean:n}]}},If=(i,e)=>{let t=[],n=_t.bikeSlots[e.bikeSlot],r=Sx(i,"Bicycle0");if(r.position.set(n.x,le.lot,n.z),r.rotation.y=Math.PI+e.bikeYaw,t.push(r),e.secondBike){let s=_t.bikeSlots[e.bikeSlot===0?1:0],o=Sx(i,"Bicycle1");o.position.set(s.x,le.lot,s.z+.05),o.rotation.y=Math.PI-e.bikeYaw*.7,t.push(o)}return t.push(...v2(i,e)),Pe("SongProps",...t)},_x=i=>{let e=[],t=[],n=[],r=_t.vending.z.map((p,x)=>{let g=[],m=u2(i,`Vending${x}`,g);return m.position.set(_t.vending.x+_t.vending.depth/2+.02,le.lot,p),m.rotation.y=Math.PI/2,g.forEach(y=>{t.push({x:m.position.x+y.z,y:le.lot+y.y,z:p-y.x,color:y.color})}),n.push({position:Tt(m.position.x+_t.vending.depth/2+.004,le.lot+_t.vending.height-.2-.43,p),rotationY:Math.PI/2,width:_t.vending.width-.12,height:.86}),m}),s=new rn(new wt(.5,.5,1,8),i.product,t.length);s.name="SampleCans",s.castShadow=!1;let o=new Uint8Array(t.length),a=new Float32Array(t.length),l=new Ve;t.forEach((p,x)=>{l.makeScale(.07,.14,.07),l.setPosition(p.x,p.y+.07,p.z),s.setMatrixAt(x,l),s.setColorAt(x,new re(1,1,1)),o[x]=p.color,a[x]=1.1});let c=[..._t.roofAc.map((p,x)=>{let g=Ex(i,`RoofAc${x}`,e);return g.position.set(p.x,ce.roofTop,p.z),g.rotation.y=x===0?0:Math.PI/2,g}),..._t.groundAc.z.map((p,x)=>{let g=Ex(i,`GroundAc${x}`,e);return g.position.set(_t.groundAc.x,le.lot,p),g.rotation.y=-Math.PI/2,g})],h=d2(i),d=p2(i),u=y2(i);return{group:Pe("Props",...r,s,...c,h.group,f2(i),d.group,m2(i),g2(i),x2(i),u.group),fans:e,productBatches:[{mesh:s,colorIndex:o,shade:a}],pylonFaces:d.faces,aFrameFaces:u.faces,vendingPanels:n,streetLampHead:h.head}};var{x0:Sn,x1:bt,z0:An,z1:Je,wall:Fn}=ce,b2=i=>{let e=i.toon("wall"),t=i.toon("interiorWall"),n=i.toon("interiorFloor"),r=i.toon("frame"),s=ce.wallHeight,o=[B(n,Sn,bt,le.lot-.02,le.floor,An,Je,{radius:.01,name:"Floor"}),B(e,Sn,bt,le.floor,s,An,An+Fn,{name:"Wall/back"}),B(e,Sn,Sn+Fn,le.floor,s,An,Je,{name:"Wall/left"}),B(e,bt-Fn,bt,le.floor,s,An,ce.rightGlassEnd,{name:"Wall/rightSolid"}),B(e,Sn,ce.frontPillarEnd,le.floor,s,Je-Fn,Je,{name:"Wall/frontPillar"}),B(e,Sn,bt,ce.glassTop,s,Je-Fn,Je,{name:"Wall/frontTransom"}),B(e,bt-Fn,bt,ce.glassTop,s,ce.rightGlassEnd,Je,{name:"Wall/rightTransom"}),B(t,Sn+Fn,bt-Fn,le.floor,s-.05,An+Fn,An+Fn+.02,{radius:.005,name:"Lining/back"}),B(t,Sn+Fn,Sn+Fn+.02,le.floor,s-.05,An+Fn,Je-Fn,{radius:.005,name:"Lining/left"}),B(t,bt-Fn-.02,bt-Fn,le.floor,s-.05,An+Fn,ce.rightGlassEnd,{radius:.005,name:"Lining/right"}),B(r,bt-.12,bt,le.floor,ce.glassTop,Je-.12,Je,{radius:.015,name:"CornerPost"}),B(r,ce.frontPillarEnd,bt,le.floor,ce.glassBottom,Je-.1,Je,{radius:.01,name:"Kick/front"}),B(r,bt-.1,bt,le.floor,ce.glassBottom,ce.rightGlassEnd,Je,{radius:.01,name:"Kick/right"}),B(r,ce.frontPillarEnd,bt,ce.glassTop-.05,ce.glassTop+.02,Je-.1,Je,{radius:.01,name:"Head/front"}),B(r,bt-.1,bt,ce.glassTop-.05,ce.glassTop+.02,ce.rightGlassEnd,Je,{radius:.01,name:"Head/right"})];return Pe("Store/Shell",...o)},M2=i=>{let e=i.glass,t=i.toon("frame"),n=ce.glassBottom,r=ce.glassTop-.05,s=r-n,o=[],a=(f,p,x,g,m)=>{let y=new Fe(f,s),S=Le(y,e,{name:m,castShadow:!1,receiveShadow:!1});return S.position.set(p,n+s/2,x),S.rotation.y=g,S.renderOrder=2,S};[[ce.frontPillarEnd,Ht.x0-.08],[Ht.x1+.08,bt-.12]].forEach(([f,p],x)=>{o.push(a(p-f,(f+p)/2,Je-.05,0,`Glass/front${x}`));let g=Math.max(1,Math.round((p-f)/1.25));for(let m=0;m<=g;m+=1){let y=f+(p-f)*m/g;o.push(B(t,y-.03,y+.03,n,r,Je-.09,Je-.01,{radius:.01,name:"Mullion"}))}});let c=i.glow("warmWindow"),h=(f,p,x,g)=>{let m=Le(new Fe(f,s*.92),c,{name:"ReflectionWindow",castShadow:!1,receiveShadow:!1});m.position.set(p,n+s*.5,x),m.rotation.y=g,m.layers.set(Dn),o.push(m)};h(bt-ce.frontPillarEnd-.2,(ce.frontPillarEnd+bt)/2,Je-.2,0),h(Je-ce.rightGlassEnd-.2,bt-.2,(Je+ce.rightGlassEnd)/2,Math.PI/2);let d=[ce.rightGlassEnd,Je-.12];o.push(a(d[1]-d[0],bt-.05,(d[0]+d[1])/2,Math.PI/2,"Glass/right"));let u=Math.max(1,Math.round((d[1]-d[0])/1.25));for(let f=0;f<=u;f+=1){let p=d[0]+(d[1]-d[0])*f/u;o.push(B(t,bt-.09,bt-.01,n,r,p-.03,p+.03,{radius:.01,name:"Mullion"}))}return Pe("Store/Glazing",...o)},S2=i=>{let e=i.toon("frame"),t=i.toon("darkMetal"),n=i.glass,r=Ht.height-le.floor-.02,s=(Ht.x0+Ht.x1)/2,o=Je+.035,a=[B(e,Ht.x0-.08,Ht.x0,le.floor,ce.glassTop,Je-.1,Je+.08,{radius:.01,name:"Jamb/left"}),B(e,Ht.x1,Ht.x1+.08,le.floor,ce.glassTop,Je-.1,Je+.08,{radius:.01,name:"Jamb/right"}),B(e,Ht.x0-.9,Ht.x1+.9,Ht.height,Ht.height+.16,Je-.02,Je+.1,{radius:.015,name:"Header"}),B(t,s-.18,s+.18,Ht.height-.07,Ht.height,Je+.04,Je+.11,{radius:.012,name:"Sensor"}),B(i.toon("rubber"),Ht.x0-.1,Ht.x1+.1,le.lot,le.lot+.012,Je+.12,Je+.85,{radius:.006,name:"Mat/out"}),B(i.toon("rubber"),Ht.x0,Ht.x1,le.floor,le.floor+.01,Je-.9,Je-.12,{radius:.006,name:"Mat/in"})],l=Le(new Fe(Ht.x1-Ht.x0,ce.glassTop-Ht.height-.16),n,{name:"Glass/transom",castShadow:!1,receiveShadow:!1});l.position.set(s,(Ht.height+.16+ce.glassTop)/2,Je-.05),l.renderOrder=2,a.push(l);let c=[];return[-1,1].forEach(h=>{let d=Ht.panelWidth,u=Le(new Fe(d-.1,r-.14),n,{name:"Glass",castShadow:!1,receiveShadow:!1});u.position.set(0,r/2+.02,0),u.renderOrder=2;let f=[B(e,-d/2,-d/2+.05,0,r,-.025,.025,{radius:.01,name:"Stile"}),B(e,d/2-.05,d/2,0,r,-.025,.025,{radius:.01,name:"Stile"}),B(e,-d/2,d/2,0,.09,-.025,.025,{radius:.01,name:"Rail"}),B(e,-d/2,d/2,r-.05,r,-.025,.025,{radius:.01,name:"Rail"}),B(t,-.02,.02,.9,1.25,.025,.045,{radius:.008,name:"Pull"})],p=Pe(h<0?"Door/left":"Door/right",...f,u);p.userData.dynamic=!0;let x=s+h*(d/2-.02);p.position.set(x,le.floor+.01,o),c.push({object:p,closedX:x,direction:h}),a.push(p)}),{group:Pe("Store/Door",...a),panels:c}},E2=i=>{let e=i.toon("roof"),t=i.toon("trim"),n=ce.overhang,r=ce.roofTop,s=ce.parapetTop,o=.1,a=[B(e,Sn-n,bt+n,ce.wallHeight,r,An-n,Je+n,{radius:.025,name:"Slab"}),B(t,Sn-n,bt+n,r,s,An-n,An-n+o,{radius:.02,name:"Parapet/back"}),B(t,Sn-n,bt+n,r,s,Je+n-o,Je+n,{radius:.02,name:"Parapet/front"}),B(t,Sn-n,Sn-n+o,r,s,An-n,Je+n,{radius:.02,name:"Parapet/left"}),B(t,bt+n-o,bt+n,r,s,An-n,Je+n,{radius:.02,name:"Parapet/right"})],l=i.toon("metal"),c=Sn-.06,h=Je-.12;return a.push(pt(l,.045,r-le.lot-.2,[c,le.lot+.2,h],{segments:10,name:"Downspout"})),a.push(At(l,new _(c,le.lot+.22,h),new _(c-.05,le.lot+.06,h+.2),.045,{name:"Downspout/elbow"})),a.push(At(l,new _(c,r-.02,h),new _(c+.18,r-.02,h+.2),.04,{name:"Downspout/head"})),Pe("Store/Roof",...a)},_2=i=>{let e=i.toon("signBase"),t=un.depth,n=[B(e,Sn-.02,bt+t,un.y0,un.y1,Je,Je+t,{radius:.03,name:"Board/front"}),B(e,bt,bt+t,un.y0,un.y1,An+.4,Je+t-.01,{radius:.03,name:"Board/right"})];[["brand0",un.y1-.07,un.y1-.01],["brand2",un.y0+.1,un.y0+.15],["brand0",un.y0+.03,un.y0+.08]].forEach(([l,c,h],d)=>{let u=i.toon(l);n.push(B(u,Sn-.01,bt+t+.01,c,h,Je+t-.02,Je+t+.008,{radius:.006,name:`Stripe/front${d}`})),n.push(B(u,bt+t-.02,bt+t+.008,c,h,An+.41,Je+t,{radius:.006,name:`Stripe/right${d}`}))});let s=un.y1-.08-(un.y0+.16),o=(un.y1-.08+un.y0+.16)/2,a=[{position:new _((Sn+bt)/2,o,Je+t+.006),rotationY:0,width:bt-Sn-.2,height:s},{position:new _(bt+t+.006,o,(An+.4+Je)/2),rotationY:Math.PI/2,width:Je-An-.6,height:s}];return{group:Pe("Store/Fascia",...n),faces:a}},T2=i=>{let e=i.toon("darkMetal"),t=i.toon("trim"),n=gt.faceWidth,r=gt.faceHeight,s=n/(2*Math.sqrt(3)),o=n/Math.sqrt(3),a=new _(gt.cx,0,gt.cz),l=[],c=[],h=[];for(let g=0;g<3;g+=1){let m=gt.azimuth+g*2*Math.PI/3,y=new _(Math.sin(m),0,Math.cos(m)),S=a.clone().addScaledVector(y,s+.012);S.y=gt.y0+r/2,c.push({position:S,rotationY:m});let v=m+Math.PI/3;h.push(a.clone().add(new _(Math.sin(v)*o,0,Math.cos(v)*o)))}for(let g=0;g<3;g+=1){let m=gt.azimuth+g*2*Math.PI/3,y=new _(Math.sin(m),0,Math.cos(m)),S=a.clone().addScaledVector(y,s-.07),v=Le(Vt(n+.06,r+.16,.14,.03),e,{name:`Panel${g}`});v.position.set(S.x,gt.y0+r/2,S.z),v.rotation.y=m,l.push(v),[gt.y0+r+.1,gt.y0-.1].forEach((R,b)=>{let w=Le(Vt(n+.14,.09,.2,.02),t,{name:b===0?"TopBeam":"BottomBeam"}),P=a.clone().addScaledVector(y,s-.04);w.position.set(P.x,R,P.z),w.rotation.y=m,l.push(w)});let A=Le(Vt(n+.1,.04,.04,.012),i.glow("neonRim"),{name:"NeonRim",castShadow:!1,receiveShadow:!1}),T=a.clone().addScaledVector(y,s+.075);A.position.set(T.x,gt.y0+r+.1,T.z),A.rotation.y=m,l.push(A)}let d=new mi;h.forEach((g,m)=>{let y=g.clone().sub(a).multiplyScalar(1.01);m===0?d.moveTo(y.x,-y.z):d.lineTo(y.x,-y.z)}),d.closePath();let u=new mr(d,{depth:.06,bevelEnabled:!0,bevelSize:.03,bevelThickness:.015,bevelSegments:1});u.rotateX(-Math.PI/2);let f=Le(u,i.toon("metal"),{name:"Lid"});f.position.set(a.x,gt.y0+r+.08,a.z),l.push(f),h.forEach((g,m)=>{let y=a.clone().sub(g).setY(0).normalize(),S=g.clone().addScaledVector(y,.18);l.push(pt(e,.06,gt.y0+r+.1-ce.roofTop,[S.x,ce.roofTop,S.z],{segments:8,name:`Post${m}`}));let v=S.clone().addScaledVector(y,.9);l.push(At(e,new _(v.x,ce.roofTop,v.z),new _(S.x,gt.y0-.1,S.z),.03,{name:"Brace"})),l.push(B(t,v.x-.14,v.x+.14,ce.roofTop,ce.roofTop+.06,v.z-.14,v.z+.14,{radius:.01,name:"BracePad"}))});let p=gt.y0+r+.08+.06+.015,x=h.map(g=>{let m=g.clone().sub(a).multiplyScalar(1.01);return new Y(m.x,-m.z)});return{group:Pe("Store/BoardTower",...l),faces:c,lid:{center:a,shape:x,topY:p}}},Tx=(i,e)=>{let t=S2(i),n=_2(i),r=T2(i);return{group:Pe("Store",b2(i),M2(i),t.group,E2(i),n.group,r.group,e),doorPanels:t.panels,boardFaces:r.faces,fasciaFaces:n.faces,boardLid:r.lid}};var wx={wall:"#cfc9bd",trim:"#7f8898",roof:"#3a404d",frame:"#272c35",interiorFloor:"#d6d0c3",interiorWall:"#ece6d9",shelf:"#c6ccd4",counter:"#e6dfcf",fridgeBody:"#d3d8de",acUnit:"#d4d6d0",mirrorPole:"#e5702a",spillLight:"#ffcf92"},Ax=["#c8423a","#2f6db0","#e7c64a","#3f8f5a","#e9e6dc","#2a2d34"],Rx=["#e8ecf2","#2f6db0","#d24d6e","#3e4655","#f0b23e"],w2=(i,e,t)=>({...wx,spillLight:Qr(wx.spillLight,t.interiorLight,.5),bike:Ax[Ps(e,"bike",Ax.length)],umbrella:Rx[Ps(e,"umbrella",Rx.length)]}),A2=.06,R2={ceilingLight:{key:"interiorLight",level:2.4},fridgeGlow:{key:"vendingLight",level:1.5},vendingGlow:{key:"vendingLight",level:1.7},lampHead:{key:"streetLight",level:3.2},warmWindow:{key:"interiorLight",level:.42},snackCase:{key:"spillLight",level:1.6},screen:{key:"led",level:1.3},redLamp:{key:"brand0",level:1},neonRim:{key:"neon",level:1.4}},Mr=8,Cx=[{from:[-Mr,de.inner+.92],to:[Mr,de.inner+.92]},{from:[Mr,de.outer-1.12],to:[-Mr,de.outer-1.12]},{from:[de.inner+.92,Mr],to:[de.inner+.92,-Mr]},{from:[de.outer-1.12,-Mr],to:[de.outer-1.12,Mr]}],C2=()=>{let i=Di.half,e=[];[-i,i].forEach(r=>[-i,i].forEach(s=>{e.push(new _(r,0,s)),(r!==s||r<0)&&e.push(new _(r,-Di.depth,s))}));let t=gt.y0+gt.faceHeight+.6,n=gt.faceWidth/Math.sqrt(3);for(let r=0;r<3;r+=1){let s=gt.azimuth+Math.PI/3+r*2*Math.PI/3;e.push(new _(gt.cx+Math.sin(s)*n,t,gt.cz+Math.cos(s)*n))}return e.push(new _(_t.pylon.x,_t.pylon.height+.3,_t.pylon.z)),e.push(new _(ce.x0,ce.parapetTop,ce.z0)),e},P2=()=>{let i=[],e=ce.z1+un.depth+.07,t=ce.x1+un.depth+.07;for(let n=ce.x0+.3;n<ce.x1;n+=.42)i.push({x:n+(Math.random()-.5)*.12,z:e,from:un.y0-.02,to:le.lot,period:1.1+Math.random()*1.8,phase:Math.random()});for(let n=ce.z1;n>ce.z0+.5;n-=.45)i.push({x:t,z:n+(Math.random()-.5)*.12,from:un.y0-.02,to:le.lot,period:1.1+Math.random()*1.8,phase:Math.random()});for(let n=0;n<4;n+=1)i.push({x:ce.x0-.12+(Math.random()-.5)*.04,z:ce.z1+.06,from:le.lot+.08,to:le.lot,period:.32+Math.random()*.12,phase:n/4});return i},L2=(i,e)=>{for(let t=i;t;t=t.parent)if(t===e)return!0;return!1},Df=class{constructor(e){this.context=e;let{materials:t,blend:n,geometryCache:r}=e;this.song=e.song;let s=Rf(e.song.seed);this.variation=s,this.doorEvents=Af(e.song.lines,s),t.defineGlows(R2),this.root.name="Konbini";let{base:o,interior:a,store:l,props:c,songProps:h}=yr(r,()=>{let p=ex(t,s.shelfSeed);return{base:jg(t),interior:p,store:Tx(t,p.group),props:_x(t),songProps:If(t,s)}});this.productBatches=[...a.productBatches,...c.productBatches],this.doorPanels=l.doorPanels,this.fans=c.fans,this.world.name="Konbini/world",this.world.add(o.group,l.group,c.group,h),this.world.traverse(p=>{if(!(p instanceof Ae)||Array.isArray(p.material))return;let x=p.material.name.startsWith("machi:glow"),g=!p.material.transparent&&p.parent!==null&&L2(p,l.group);(x||g)&&p.layers.enable(Dn)}),this.surfaces={road:[o.roadSurface],lot:o.lotSurfaces},this.puddles={offset:s.puddleOffset,amount:s.puddleAmount},Bs(this.world),this.songProps=h,this.lights=new cu(n,t,c.streetLampHead),this.signs=new hu(t,n,{boardFaces:l.boardFaces,fasciaFaces:l.fasciaFaces,pylonFaces:c.pylonFaces,aFrameFaces:c.aFrameFaces,boardLid:l.boardLid}),this.signs.group.traverse(p=>{p instanceof Ae&&!p.name.startsWith("Poster")&&!p.name.startsWith("AFrame")&&p.name!=="Board/roofLogo"&&p.layers.enable(Dn)});let d=ou(Di.half);this.traffic=yr(r,()=>new Fo(t,n,d,Cx,le.road)),this.nobori=new Do(t,[-3.25,-2.5,-1.78].map(p=>({x:p,y:le.lot,z:1.9,rotationY:.35})));let u=c.streetLampHead;this.lightCones=new es(t,n,[{apex:u,target:new _(u.x-.2,le.road,u.z),radius:1.65,gain:1}]),this.steam=new ts(t,n,[{position:new _(-2.4,le.road+.02,(de.inner+de.outer)/2+.3),puffs:7,period:4.4,size:1},{position:new _(_t.roofAc[0].x-.12,ce.roofTop+.68,_t.roofAc[0].z+.2),puffs:5,period:3.3,size:.6}]),this.root.add(this.world,this.lights.group,this.signs.group,this.traffic.group,this.nobori.group,this.lightCones.mesh,this.steam.mesh);let f=new _(Math.sin(gt.azimuth),0,Math.cos(gt.azimuth)).multiplyScalar(gt.faceWidth/(2*Math.sqrt(3))+.8);this.weather={half:Di.half,groundY:le.lot*.5,roofs:[{x0:ce.x0-ce.overhang,z0:ce.z0-ce.overhang,x1:ce.x1+ce.overhang,z1:ce.z1+ce.overhang,y:ce.roofTop}],drips:P2(),glints:[{position:new _(u.x-.2,2.4,u.z),radius:1.7},{position:new _((ce.frontPillarEnd+ce.x1)/2,1.5,ce.z1+.9),radius:2},{position:new _(gt.cx+f.x,gt.y0+gt.faceHeight*.55,gt.cz+f.z),radius:2.1}],windYaw:s.windYaw,windSlant:s.windSlant},this.framing={points:C2(),view:{...Zg}},this.glowA=new qe((ce.frontPillarEnd+ce.x1)/2+.6,0,ce.z1+.9,3.4),this.glowB=new qe(u.x,0,u.z,2.3),this.syncColors(),e.invalidateShadows()}context;root=new nt;framing;weather;reflectionPlaneY=.06;surfaces;puddles;focusPoint=new _(gt.cx+Math.sin(gt.azimuth)*gt.faceWidth/(2*Math.sqrt(3)),gt.y0+gt.faceHeight/2,gt.cz+Math.cos(gt.azimuth)*gt.faceWidth/(2*Math.sqrt(3)));world=new nt;songProps;productBatches;doorPanels;fans;lights;signs;traffic;nobori;lightCones;steam;glowA;glowB;variation;song;doorEvents;doorOpenness=0;shadowDoorOpenness=0;setContent(e){this.signs.setContent(e);let t=e.icons,{palette:n}=e;this.nobori.paint({font:e.font,fallbacks:e.fallbacks,faces:[{background:n.brand[0],ink:"#ffffff",text:e.song.title||e.song.album||"\u753A\u666F"},{background:n.brand[2],ink:"#ffffff",text:(e.theme.provider==="AI"?e.theme.name:"")||"\u65B0\u767A\u58F2",icon:t[0]},{background:n.brand[1],ink:n.signText,text:"\u304A\u3067\u3093"}]})}swapSong(e,t){let n=e.seed!==this.song.seed;this.song=e,this.variation=Rf(e.seed),n&&this.rebuildSongProps(),this.doorEvents=Af(e.lines,this.variation),this.setContent(t)}rebuildSongProps(){let e=new Set(this.context.geometryCache.values());this.songProps.removeFromParent(),this.songProps.traverse(r=>{r instanceof Ae&&!e.has(r.geometry)&&r.geometry.dispose()});let t=new nt,n=yr(this.context.geometryCache,()=>If(this.context.materials,this.variation));t.add(n),Bs(t),n.removeFromParent(),this.world.add(n),this.songProps=n,this.context.invalidateShadows()}direct(e){let{songTime:t,ambientTime:n,chorus:r,staticMode:s}=e;e.targetChanged?this.signs.showBoard(e.target,e.lines,e.immediate,e.showText):e.preheat&&this.signs.preheat(e.preheat,e.lines,e.showText);let{environment:o,look:a}=e,l=s?1:Pi(n+3.1,`${e.seed}:street`,.45),c=a.streetLamps*(.75+.25*l),h=lx(this.doorEvents,t,this.variation,this.song.isInstrumental||e.lines.length===0);if(Math.abs(h-this.doorOpenness)>1e-4){this.doorOpenness=h;let x=h===0||h===1;(Math.abs(h-this.shadowDoorOpenness)>=A2||x&&h!==this.shadowDoorOpenness)&&(this.shadowDoorOpenness=h,this.context.invalidateShadows())}let{beat:d}=e,u=(1+.1*r+.06*this.doorOpenness)*a.artificial*d.warm;this.lights.setLevels({interior:u,street:c,pools:(1-.85*o.daylight)*(1+d.thump)}),this.context.materials.setGlowLevel("neonRim",(.75+.25*e.flicker)*(1+.4*r)*a.artificial*kn(d,1)),this.context.materials.setGlowLevel("lampHead",.15+.85*a.streetLamps),this.traffic.group.visible=!s,this.traffic.update(n,e.seed,e.trafficChance),this.nobori.update(n,.35+.65*Math.min(1,e.rain)),this.lightCones.update(n,c*(1-.6*o.daylight)),this.steam.update(n,e.atmosphere.wind);let f=e.atmosphere;f.glowA.copy(this.glowA),f.glowB.copy(this.glowB);let p=1-.85*o.daylight;f.glowColorA.copy(this.context.blend.get("interiorLight")).multiplyScalar(.55*u*p),f.glowColorB.copy(this.context.blend.get("streetLight")).multiplyScalar(.42*c*p),this.signs.update({songTime:t,ambientTime:n,delta:e.delta,staticMode:s,chorus:r,audio:e.audio,flicker:e.flicker,beat:d}),this.fans.forEach((x,g)=>{x.rotation.z=-n*(this.variation.fanSpeed+g*.37)*Math.PI*2}),this.doorPanels.forEach(x=>{x.object.position.x=x.closedX+x.direction*.86*this.doorOpenness})}syncColors(){this.context.materials.syncColors(),this.lights.sync(),this.traffic.syncColors(),this.lightCones.syncColors(),this.steam.syncColors();let e=new re;this.productBatches.forEach(t=>{for(let n=0;n<t.colorIndex.length;n+=1)e.copy(this.context.blend.get(`product${t.colorIndex[n]}`)).multiplyScalar(t.shade[n]),t.mesh.setColorAt(n,e);t.mesh.instanceColor&&(t.mesh.instanceColor.needsUpdate=!0)})}get busy(){return this.signs.busy}nextCar(e,t,n){for(let r=e;r<e+120;r+=.04){let s=Lo(r,t,Cx,n);if(s&&Math.abs(s.distance-Mr)<.3)return r}return null}dispose(){let e=new Set(this.context.geometryCache.values());this.root.traverse(t=>{(t instanceof Ae||t instanceof Hi||t instanceof zi)&&e.add(t.geometry)}),e.forEach(t=>t.dispose()),this.lights.dispose(),this.signs.dispose(),this.traffic.dispose(),this.nobori.dispose(),this.lightCones.dispose(),this.steam.dispose(),this.context.materials.dispose(),this.root.removeFromParent()}},Px={resolveArt:w2,create:i=>new Df(i)};var Bf=Math.PI/180,Pt={ground:.02,floor:.06},Fs={ground:3,height:1},Xn=[{name:"L0",x0:-6,x1:-3,z0:-6,z1:-1.8,height:6.9,wall:"wallA"},{name:"L1",x0:-6,x1:-3.35,z0:-1.8,z1:-.2,height:7.3,wall:"wallB"},{name:"L2",x0:-6,x1:-3.6,z0:-.2,z1:1.3,height:6.6,wall:"wallD"},{name:"L3",x0:-6,x1:-3.2,z0:1.3,z1:2.9,height:6.2,wall:"wallC"},{name:"L4",x0:-6,x1:-3.45,z0:2.9,z1:4.5,height:5.2,wall:"wallE"},{name:"L5",x0:-6,x1:-3.75,z0:4.5,z1:6,height:4,wall:"wallD"},{name:"B0",x0:-3,x1:-1.6,z0:-6,z1:-1.8,height:6.4,wall:"wallE"},{name:"B0b",x0:-1.6,x1:-.3,z0:-6,z1:-2.05,height:7,wall:"wallC"},{name:"B1",x0:-.3,x1:4.5,z0:-6,z1:-1.5,height:6.2,wall:"wallA",hollow:{x0:-.1,x1:4.3,z0:-4.2,y1:2.95}},{name:"B2",x0:4.5,x1:6,z0:-6,z1:-2.3,height:5.4,wall:"wallB"}],Lx=i=>{let e=Xn.find(t=>t.name.startsWith("L")&&i>=t.z0&&i<t.z1);return e?e.x1:-3.4},Bt={x0:-.1,x1:4.3,front:-1.5,glass:-1.62,back:-4.2,ceiling:2.95,door:[3.3,4.2],counter:{x0:.2,x1:3,z0:-3.4,z1:-2.85,height:1.05}},sn={x:2.1,y:2.68,z:-1.38,width:3.9,height:.46},Yn={x:2.1,y:3.09,z:-1.41,width:4.2,height:.17},lt={x:2.1,y:4.22,z:-1.38,width:4.2,height:1.8},Ff=[{axis:"x",wall:-3.45,tip:-2.65,y0:2.95,y1:4.75,at:3.65,vertical:!0,role:"artist"},{axis:"x",wall:-3.6,tip:-1.35,y0:5.15,y1:5.95,at:.55,vertical:!1,role:"shop"},{axis:"x",wall:-3.35,tip:-2.67,y0:3.3,y1:5.5,at:-.85,vertical:!0,role:"shop"},{axis:"x",wall:-3.2,tip:-1.45,y0:3.45,y1:4.2,at:2.25,vertical:!1,role:"shop"},{axis:"x",wall:-3.2,tip:-1.95,y0:4.45,y1:5.05,at:1.5,vertical:!1,role:"shop"},{axis:"x",wall:-3.75,tip:-3.1,y0:2.6,y1:3.75,at:5.25,vertical:!0,role:"shop"},{axis:"z",wall:-2.05,tip:-1.3,y0:3.4,y1:5.7,at:-.72,vertical:!0,role:"shop"},{axis:"z",wall:-1.8,tip:-1.25,y0:4,y1:5.5,at:-2.2,vertical:!0,role:"shop"}],Nf=.16,ci={x0:-.05,x1:2.45,z:-2.15,y0:6.6,y1:7.5},gn={x:.9,z:2.3,y:3,width:3,height:1.1,rotationY:30*Bf},sr={x0:4.1,x1:5.85,z0:1.3,z1:2.25,counter:1,back:2.1,canopy:2.35},Ix={x:4.85,z:3.25},tl={x:5.55,z:-1.15,height:7,lampArm:1.25,lampY:5.05},Dx={x:4.95,z:-1.95},Bx={azimuth:30*Bf,elevation:30*Bf,zoom:1.55};var Fx=["#c98a3a","#2f6b45","#d9e4e8","#3d6fb6","#a8323a","#e0b84f","#7a4a2a"],Nx=(i,e)=>{let t=Gn(`kowloon:bar:${e}`),{x0:n,x1:r,glass:s,back:o,ceiling:a}=Bt,l=i.toon("barFrame"),c=[B(i.toon("barFloor"),n,r,0,Pt.floor,o,s,{radius:.005,name:"Floor"}),B(i.toon("barWall"),n,r,a-.05,a,o,s,{radius:0,name:"Ceiling"}),B(i.toon("barWall"),n,n+.04,Pt.floor,a,o,s,{radius:0,name:"Wall"}),B(i.toon("barWall"),r-.04,r,Pt.floor,a,o,s,{radius:0,name:"Wall"}),B(i.toon("barWall"),n,r,Pt.floor,a,o,o+.04,{radius:0,name:"Wall"}),B(l,n-.22,n+.01,0,a,s-.02,Bt.front+.03,{radius:.01,name:"Pier"}),B(l,r-.01,r+.22,0,a,s-.02,Bt.front+.03,{radius:.01,name:"Pier"}),B(l,n,Bt.door[0],0,.36,s-.06,s+.04,{radius:.01,name:"Kick"}),B(l,n,r,2.32,2.4,s-.06,s+.04,{radius:.01,name:"Head"}),B(i.toon("slab"),Bt.door[0]-.1,Bt.door[1]+.1,0,Pt.floor,s,Bt.front+.3,{radius:.01,name:"Step"})],h=i.glass,d=(U,F,G,k,ee)=>{let K=Le(new Fe(F-U,k-G),h,{name:ee,castShadow:!1,receiveShadow:!1});return K.position.set((U+F)/2,(G+k)/2,s),K.renderOrder=2,K};c.push(d(n,Bt.door[0],.36,2.32,"Glass/window"));let u=Math.max(1,Math.round((Bt.door[0]-n)/1.1));for(let U=0;U<=u;U+=1){let F=n+(Bt.door[0]-n)*U/u;c.push(B(l,F-.03,F+.03,.36,2.32,s-.04,s+.03,{radius:.01,name:"Mullion"}))}let[f,p]=Bt.door;c.push(B(l,f,f+.07,Pt.floor,2.32,s-.04,s+.04,{radius:.01,name:"Door"}),B(l,p-.07,p,Pt.floor,2.32,s-.04,s+.04,{radius:.01,name:"Door"}),B(l,f,p,Pt.floor,Pt.floor+.12,s-.04,s+.04,{radius:.01,name:"Door"}),B(i.toon("chrome"),p-.2,p-.16,.9,1.4,s+.03,s+.07,{radius:.01,name:"Door"}),d(f+.07,p-.07,Pt.floor+.12,2.32,"Glass/door"),B(l,r-.2,r,.36,2.32,s-.04,s+.04,{radius:.01,name:"Pier"}));let x=n+.35,g=Bt.counter.x1+.15;c.push(B(i.glow("barBacklight"),x,g,1,2.55,o+.04,o+.06,{radius:0,name:"Backlight"}));let m=[1.05,1.55,2.05];m.forEach(U=>c.push(B(i.toon("counterTop"),x,g,U-.03,U,o+.06,o+.3,{radius:.005,name:"Shelf"})));let y=[];m.forEach(U=>{let F=x+.08;for(;F<g-.08;)t()>.12&&y.push({x:F,y:U,z:o+.17+(t()-.5)*.06,h:.2+t()*.14,color:Fx[Math.floor(t()*Fx.length)]}),F+=.1+t()*.05});let S=new wt(.032,.04,1,8).translate(0,.5,0),v=new rn(S,i.product,y.length);v.name="Bar/bottles",v.castShadow=!1;let A=new Ve,T=new re;y.forEach((U,F)=>{A.makeScale(1,U.h,1).setPosition(U.x,U.y,U.z),v.setMatrixAt(F,A),v.setColorAt(F,T.set(U.color))});let R=Bt.counter;c.push(B(i.toon("counter"),R.x0,R.x1,Pt.floor,R.height-.05,R.z0,R.z1,{radius:.02,name:"Counter"}),B(i.toon("counterTop"),R.x0-.06,R.x1+.06,R.height-.05,R.height,R.z0-.04,R.z1+.1,{radius:.015,name:"CounterTop"}),B(i.glow("barStrip"),R.x0,R.x1,R.height-.11,R.height-.08,R.z1+.005,R.z1+.03,{radius:0,name:"Strip"}),B(i.toon("chrome"),R.x0+.05,R.x1-.05,.22,.25,R.z1+.08,R.z1+.11,{radius:.01,name:"FootRail"}));let b=5;for(let U=0;U<b;U+=1){let F=R.x0+.3+(R.x1-R.x0-.6)*U/(b-1),G=R.z1+.42;c.push(pt(i.toon("chrome"),.15,.03,[F,Pt.floor,G],{name:"Stool",segments:12}),pt(i.toon("chrome"),.025,.7,[F,Pt.floor,G],{name:"Stool",segments:6}),pt(i.toon("stool"),.17,.08,[F,.74,G],{name:"Stool",segments:14}))}[.25,.5,.75].forEach(U=>{let F=R.x0+(R.x1-R.x0)*U,G=(R.z0+R.z1)/2+.25;c.push(pt(i.toon("wire"),.008,a-2.25,[F,2.25,G],{name:"Pendant",segments:4}));let k=Le(new gi(.09,12,8),i.glow("pendant"),{name:"Pendant",castShadow:!1});k.position.set(F,2.2,G),c.push(k)});let w=(R.x1+r)/2+.15,P=o+.32;c.push(B(i.toon("jukebox"),w-.32,w+.32,Pt.floor,1.05,P-.22,P+.22,{radius:.04,name:"Jukebox"}),B(i.toon("windowDark"),w-.22,w+.22,.55,.95,P+.2,P+.235,{radius:.01,name:"Jukebox"}));let L=Le(new wt(.32,.32,.44,16,1,!1,-Math.PI/2,Math.PI),i.glow("jukebox"),{name:"Jukebox/arch",castShadow:!1});L.rotation.x=Math.PI/2,L.position.set(w,1.05,P),c.push(L);let O=i.toon("signBox");c.push(B(O,sn.x-sn.width/2-.08,sn.x+sn.width/2+.08,sn.y-sn.height/2-.06,sn.y+sn.height/2+.06,Bt.front,sn.z-.005,{radius:.02,name:"SignBox"}),B(O,Yn.x-Yn.width/2-.05,Yn.x+Yn.width/2+.05,Yn.y-Yn.height/2-.04,Yn.y+Yn.height/2+.04,Bt.front,Yn.z-.005,{radius:.01,name:"TickerBox"}),B(i.toon("screenFrame"),lt.x-lt.width/2-.1,lt.x+lt.width/2+.1,lt.y-lt.height/2-.08,lt.y+lt.height/2+.08,Bt.front,lt.z-.005,{radius:.03,name:"ScreenFrame"}));let D=Le(new Fe(Bt.door[1]-n-.2,1.8),i.glow("barWindow"),{name:"ReflectionWindow",castShadow:!1,receiveShadow:!1});return D.position.set((n+Bt.door[1])/2,1.3,s-.15),D.layers.set(Dn),c.push(D),{group:Pe("Bar",...c,v),bottles:v}};var I2=["#ffc47a","#ffd39a","#cfe2f5","#b4f0cf","#ff8fd0","#8fc8f5"],D2=[.3,.16,.22,.12,.1,.1],Ox=["#f1efe8","#a9c8e8","#d0463c","#e8c24a","#f0a3c0","#2c3d63","#9a9fa6","#6fb08a"],Hf=new _(0,1,0),B2=i=>[{block:i,origin:new _(i.x0,0,i.z1),along:new _(1,0,0),normal:new _(0,0,1),width:i.x1-i.x0,rotationY:0},{block:i,origin:new _(i.x1,0,i.z1),along:new _(0,0,-1),normal:new _(1,0,0),width:i.z1-i.z0,rotationY:Math.PI/2},{block:i,origin:new _(i.x0,0,i.z0),along:new _(0,0,1),normal:new _(-1,0,0),width:i.z1-i.z0,rotationY:-Math.PI/2}],uu=(i,e=.01)=>Xn.some(t=>i.x>t.x0+e&&i.x<t.x1-e&&i.z>t.z0+e&&i.z<t.z1-e&&i.y<t.height-e),du=(i,e)=>e.some(t=>t.containsPoint(i)),ti=(i,e,t,n=0)=>i.origin.clone().addScaledVector(i.along,e).addScaledVector(Hf,t).addScaledVector(i.normal,n),Ho=(i,e,t,n,r,s,o)=>new pn().setFromPoints([ti(i,e,n,s),ti(i,t,r,o)]),Of=(i,e)=>e.some(t=>t.intersectsBox(i)),ei=(i,e,t,n,r,s,o)=>{let a=Le(Vt(r[0],r[1],r[2],0),i,{name:o});return a.position.copy(ti(e,t,n+r[1]/2,s)),a.rotation.y=e.rotationY,a},F2=(i,e)=>{let t=i()*e.reduce((n,r)=>n+r,0);for(let n=0;n<e.length;n+=1)if(t-=e[n],t<=0)return n;return e.length-1},Uf=(i,e,t,n,r=!1)=>{let s=new rn(i,e,Math.max(1,t.length));s.name=n,s.count=t.length,s.castShadow=r,s.receiveShadow=!0;let o=new Ve,a=new Cn,l=new re;return t.forEach((c,h)=>{a.setFromAxisAngle(Hf,c.rotationY),o.compose(c.position,a,c.scale),s.setMatrixAt(h,o),c.color&&s.setColorAt(h,l.set(c.color))}),s.instanceMatrix.needsUpdate=!0,s.instanceColor&&(s.instanceColor.needsUpdate=!0),s},Ux=(i,e,t,n,r=[])=>{let s=Gn(`kowloon:blocks:${e}`),o=i.toon("windowFrame"),a=i.toon("slab"),l=[i.toon("cage"),i.toon("rust")],c=i.toon("ac"),h=i.toon("acGrille"),d=i.toon("pipe"),u=i.toon("bamboo"),f=i.toon("stain"),p=[],x=[],g=[],m=[],y=[],S=[],v=D=>Of(D,S)?!1:(S.push(D),!0),A=[...n,...t],T=[...r,...Xn.flatMap(D=>D.hollow?[new pn(new _(D.hollow.x0,0,D.z1-.05),new _(D.hollow.x1,D.hollow.y1,D.z1+.5))]:[])],R=(D,U,F,G,k,ee)=>{let K={position:ti(D,U,F,ee),rotationY:D.rotationY,scale:new _(G,k,1)};s()<.46?x.push({...K,color:I2[F2(s,D2)]}):g.push(K)};Xn.forEach(D=>{let U=[],F=i.toon(D.wall),G=D.hollow;G?U.push(B(F,D.x0,D.x1,G.y1,D.height,D.z0,D.z1,{radius:.02,name:"Body"}),B(F,D.x0,D.x1,0,G.y1,D.z0,G.z0,{radius:.02,name:"Body"}),B(F,D.x0,G.x0,0,G.y1,G.z0,D.z1,{radius:.02,name:"Body"}),B(F,G.x1,D.x1,0,G.y1,G.z0,D.z1,{radius:.02,name:"Body"})):U.push(B(F,D.x0,D.x1,0,D.height,D.z0,D.z1,{radius:.02,name:"Body"})),B2(D).forEach(K=>{let pe=ti(K,K.width/2,D.height-.5,.2),ue=Math.abs(pe.x)>6||Math.abs(pe.z)>6;for(let Ze=Fs.ground;Ze<D.height-.3;Ze+=Fs.height)if(U.push(ei(a,K,K.width/2,Ze-.03,[K.width,.06,.1],0,"Slab")),!ue&&s()<.14){let J=Math.min(K.width-.2,.9+s()*1.6),$=.1+J/2+s()*(K.width-.2-J);!uu(ti(K,$,Ze+.1,.15))&&!du(ti(K,$,Ze,.1),t)&&U.push(ei(i.glow(s()<.55?"stripPink":"stripCyan"),K,$,Ze+.03,[J,.035,.03],.06,"Strip"))}let Te=Math.max(1,Math.floor((K.width-.2)/.64)),ht=K.width/Te,Ft=1+Math.floor(s()*2);for(let Ze=0;Ze<Ft;Ze+=1){let J=s(),$=Te>1?(1+Math.floor(J*(Te-1)))*ht:J<.5?.12:K.width-.12;if(uu(ti(K,$,D.height-.4,.12)))continue;let ie=D.height-.1,Be=Of(Ho(K,$-.05,$+.05,0,Fs.ground,.04,.14),T)?Fs.ground-.03:0,je=Ho(K,$-.05,$+.05,Be,ie,.04,.14);if(Of(je,A)||!v(je))continue;let Oe=ti(K,$,0,.09);U.push(pt(d,.045,ie-Be,[Oe.x,Be,Oe.z],{name:"Pipe",segments:6}))}for(let Ze=Fs.ground;Ze+.85<=D.height-.15;Ze+=Fs.height)for(let J=0;J<Te;J+=1){let $=(J+.5)*ht+(s()-.5)*.08,ie=Ze+.55,Be=[-.27,0,.27].map(Re=>ti(K,$+Re,ie,.12));if(Be.some(Re=>uu(Re))||Be.some(Re=>du(Re,t)))continue;let je=[...n,...t],Oe=(Re,Q=0)=>[-.26,0,.26].some(se=>du(ti(K,$+se,ie+Q,Re),je)),St=s();if(!ue&&St<.08&&!Oe(.3)&&v(Ho(K,$-.3,$+.3,Ze+.06,Ze+.92,0,.4))){let Re=s()<.5?"wallD":"wallB";U.push(ei(i.toon(Re),K,$,Ze+.06,[.6,.86,.4],.2,"Addition")),U.push(ei(o,K,$,Ze+.3,[.42,.44,.04],.41,"Frame")),R(K,$,ie+.02,.32,.34,.435);continue}if(U.push(ei(o,K,$,ie-.3,[.46,.6,.06],0,"Frame")),U.push(ei(a,K,$,ie-.33,[.52,.04,.12],.02,"Sill")),R(K,$,ie,.36,.48,.035),!ue){if(St<.36&&!Oe(.15)&&v(Ho(K,$-.27,$+.27,ie-.37,ie+.37,0,.25))){let Re=l[s()<.35?1:0],Q=.24,se=ie-.34,oe=ie+.34;U.push(ei(Re,K,$,oe,[.54,.03,Q],Q/2,"Cage")),U.push(ei(Re,K,$,se-.03,[.54,.03,Q],Q/2,"Cage")),[-.25,-.125,0,.125,.25].forEach(fe=>U.push(ei(Re,K,$+fe,se,[.02,oe-se,.02],Q,"Cage"))),U.push(ei(Re,K,$,ie,[.54,.02,.02],Q,"Cage")),[-.25,.25].forEach(fe=>U.push(ei(Re,K,$+fe,ie,[.02,.02,Q],Q/2,"Cage"))),s()<.4&&U.push(ei(i.toon("plant"),K,$+(s()-.5)*.24,se,[.14,.14,.14],.14,"Plant"))}else if(St<.7&&!Oe(.2,-.4)&&v(Ho(K,$-.21,$+.21,ie-.72,ie-.42,0,.33))){let Re=ie-.72;if(U.push(ei(c,K,$,Re,[.42,.3,.32],.16,"AC")),U.push(ei(h,K,$-.04,Re+.05,[.28,.2,.02],.325,"AC")),s()<.45){let Q=.45+s()*.7;U.push(ei(f,K,$+(s()-.5)*.2,Re-Q,[.08+s()*.08,Q,.012],.006,"Stain"))}if(y.length<28&&s()<.6){let Q=ti(K,$+.12,Re,.3);y.push({x:Q.x,z:Q.z,from:Re,to:Pt.ground,period:1.4+s()*2.2,phase:s()})}}else if(St<.82&&!Oe(.6,.35)&&v(Ho(K,$-.03,$+.03,ie-.08,ie+.4,0,.96))){let Re=ie+.38,Q=ti(K,$,Re,.02),se=ti(K,$,Re,.95),oe=Le(new wt(.014,.014,.93,5),u,{name:"Bamboo",castShadow:!1});oe.position.copy(Q).add(se).multiplyScalar(.5),oe.quaternion.setFromUnitVectors(Hf,K.normal),U.push(oe);let fe=2+Math.floor(s()*2),xe=Array.from({length:fe},()=>({w:.16+s()*.12,h:.26+s()*.18,shift:s(),color:Ox[Math.floor(s()*Ox.length)]})),[Ye,He,Qe]=[.12,.92,.03],rt=He-Ye-Qe*(fe-1),I=xe.reduce((M,z)=>M+z.w,0),It=Math.min(1,rt/I),xt=(rt-I*It)/fe,C=Ye;xe.forEach(M=>{let z=M.w*It;C+=xt*M.shift,m.push({position:ti(K,$,Re-M.h/2-.01,C+z/2),rotationY:K.rotationY+Math.PI/2,scale:new _(z,M.h,.018),color:M.color}),C+=z+Qe+xt*(1-M.shift)})}}}});let k=D.height;U.push(B(i.toon("roofTar"),D.x0+.06,D.x1-.06,k,k+.03,D.z0+.06,D.z1-.06,{radius:.01,name:"Roof"}));let ee=i.toon("slab");U.push(B(ee,D.x0,D.x1,k,k+.26,D.z1-.08,D.z1,{radius:.01,name:"Parapet"})),U.push(B(ee,D.x0,D.x1,k,k+.26,D.z0,D.z0+.08,{radius:.01,name:"Parapet"})),U.push(B(ee,D.x0,D.x0+.08,k,k+.26,D.z0,D.z1,{radius:.01,name:"Parapet"})),U.push(B(ee,D.x1-.08,D.x1,k,k+.26,D.z0,D.z1,{radius:.01,name:"Parapet"})),U.push(...N2(i,D,s,t)),p.push(Pe(`Block/${D.name}`,...U))});let b=new Fe(1,1),w=i.track(new Ct({color:16777215}));w.name="machi:glow:windows";let P=Uf(b,w,x,"Windows/lit"),L=Uf(b,i.toon("windowDark"),g,"Windows/dark"),O=Uf(new ri(1,1,1),i.product,m,"Laundry",!0);return{group:Pe("Blocks",...p,P,L,O),litWindows:{mesh:P,material:w},darkWindows:L,clothes:O,drips:y}},N2=(i,e,t,n)=>{let r=[],s=e.height+.03,o=i.toon("tank"),a=i.toon("antenna"),l=(h,d,u,f)=>[[h-u,d-u],[h+u,d-u],[h-u,d+u],[h+u,d+u]].every(([x,g])=>{if(x<e.x0+.15||x>e.x1-.15||g<e.z0+.15||g>e.z1-.15)return!1;let m=new _(x,s+f*.5,g);return!uu(m)&&!du(m,n)}),c=.95;for(let h=e.x0+.6;h<e.x1-.4;h+=c)for(let d=e.z0+.6;d<e.z1-.4;d+=c){let u=h+(t()-.5)*.4,f=d+(t()-.5)*.4,p=t();if(p<.22&&l(u,f,.4,1))[[-.22,-.22],[.22,-.22],[-.22,.22],[.22,.22]].forEach(([x,g])=>{r.push(Me(a,[.05,.36,.05],[u+x,s,f+g],{radius:0,name:"TankLeg"}))}),r.push(pt(o,.33,.6,[u,s+.36,f],{name:"Tank",segments:14}));else if(p<.36&&l(u,f,.55,1)){let x=t()<.5?"wallD":"shutter";r.push(Me(i.toon(x),[1,.85,.85],[u,s,f],{radius:.02,name:"Shack"})),r.push(Me(i.toon("roofTar"),[1.12,.05,.98],[u,s+.85,f],{radius:.01,name:"Shack"})),r.push(Me(i.toon("windowDark"),[.32,.62,.04],[u+.2,s,f+.43],{radius:0,name:"Shack"}))}else if(p<.68&&l(u,f,.32,1.4)){let x=.9+t()*.6;r.push(pt(a,.018,x,[u,s,f],{name:"Antenna",segments:5}));let g=t()*Math.PI;[.55,.75,.92].forEach((m,y)=>{let S=Me(a,[.62-y*.12,.016,.016],[u,s+x*m,f],{radius:0,name:"Antenna"});S.rotation.y=g,r.push(S)})}else if(p<.76&&l(u,f,.3,.8)){r.push(pt(a,.025,.35,[u,s,f],{name:"Dish",segments:5}));let x=Le(new gi(.26,12,6,0,Math.PI*2,0,Math.PI*.32),i.toon("ac"),{name:"Dish"});x.position.set(u,s+.42,f),x.rotation.set(-.9-t()*.4,t()*Math.PI*2,0,"YXZ"),r.push(x)}else p<.86&&l(u,f,.36,.6)&&(r.push(Me(i.toon("ac"),[.62,.48,.48],[u,s,f],{radius:.02,name:"RoofAC"})),r.push(Me(i.toon("acGrille"),[.4,.04,.4],[u,s+.48,f],{radius:0,name:"RoofAC"})))}return r};var fu=class{constructor(e,t,n,r){this.blend=e;this.group.name="KowloonLights";let s=(a,l,c,h,d,u)=>{let f=new xr(16777215,l,c,2);f.position.copy(h),f.name=`Lights/${u}`,this.points.push({light:f,key:a,intensity:l,source:d}),this.group.add(f)};s("barLight",4.2,6,new _((Bt.x0+Bt.x1)/2,2.3,(Bt.back+Bt.glass)/2+.3),"bar","bar"),s("boardLit",2.2,6,new _(lt.x,lt.y-.6,lt.z+1.6),"screen","screen"),s("neonPink",3.6,6.5,new _(-2.4,4.3,1.4),"neon","neonPink"),s("neonCyan",2.6,5.5,new _(-1.7,4.9,-.9),"neon","neonCyan"),s("holo",1.6,4,new _(gn.x,gn.y-.3,gn.z+.3),"holo","holo"),s("interiorLight",3,4.5,r.clone().add(new _(0,-.1,0)),"stall","stall"),this.lamp=new $i(16777215,20,9,.85,.6,2),this.lamp.name="Lights/lamp",this.lamp.position.copy(n),this.lamp.target.position.set(n.x-.25,0,n.z+.1),this.glow.name="Lights/cityGlow",this.group.add(this.lamp,this.lamp.target,this.glow);let o=(a,l,c,h,d)=>{let u=t.track(new Ct({color:16777215,map:this.texture,transparent:!0,blending:$t,depthWrite:!1})),f=new Fe(h[0],h[1]).rotateX(-Math.PI/2),p=new Ae(f,u);p.position.set(d[0],Pt.ground+.008,d[1]),p.renderOrder=1,p.name=`Pool/${c}`,this.pools.push({mesh:p,material:u,key:a,level:l,source:c}),this.group.add(p)};o("barLight",.34,"bar",[4.8,2.4],[(Bt.x0+Bt.x1)/2,Bt.front+1]),o("neonPink",.3,"neon",[3.6,4.2],[-2.3,1.4]),o("neonCyan",.22,"neon",[2.6,2.4],[-1.6,-.6]),o("holo",.26,"holo",[2.4,1.8],[gn.x,gn.z+.2]),o("interiorLight",.32,"stall",[2.6,2.4],[(sr.x0+sr.x1)/2,sr.z1+.7]),o("lampCool",.4,"lamp",[3,3],[n.x-.25,n.z+.1]),this.sync()}blend;group=new nt;points=[];lamp;glow=new _a(16777215,0);pools=[];texture=$r();levels={bar:1,screen:1,neon:1,holo:1,stall:1,lamp:1,pools:1};setLevels(e){let t=this.levels;Object.keys(e).every(n=>t[n]===e[n])||(this.levels=e,this.sync())}sync(){let e=this.levels;this.points.forEach(({light:t,key:n,intensity:r,source:s})=>{t.color.copy(this.blend.get(n)),t.intensity=r*e[s]}),this.glow.color.copy(this.blend.get("cityGlow")),this.glow.intensity=1.1*e.neon*e.pools,this.lamp.color.copy(this.blend.get("lampCool")),this.lamp.intensity=20*e.lamp,this.pools.forEach(({material:t,key:n,level:r,source:s})=>{t.color.copy(this.blend.get(n)).multiplyScalar(r*e[s]*e.pools)})}dispose(){this.pools.forEach(e=>e.mesh.geometry.dispose()),this.texture.dispose()}};var Gx=(i,e,t)=>{let n=t.title||"KOWLOON";if(i.kind==="line"){let r=e.slice(i.index+1).find(o=>o.fullText.trim());if(r)return{label:"NEXT",text:r.fullText.trim()};let s=e[i.index]?.translation?.trim();if(s)return{label:"TRANSLATION",text:s}}return{label:"NOW PLAYING",text:t.artist?`${n} \u2014 ${t.artist}`:n}},Hx={width:1024,height:376},zo=.35,zx=`
varying vec2 vUv;
void main() {
    vUv = uv;
    gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0);
}
`,O2=`
uniform sampler2D uMap;
uniform vec3 uColor;
uniform float uTime;
uniform float uLevel;
uniform float uGlitch;
uniform float uAspect;
varying vec2 vUv;
float hHash(float n) { return fract(sin(n * 91.7) * 43758.5453); }
void main() {
    vec2 uv = vUv;
    // \u6362\u5B57\u65F6\u51E0\u6761\u6A2A\u5E26\u9519\u5F00\u3002
    float band = floor(uv.y * 26.0);
    float tear = hHash(band + floor(uTime * 24.0) * 3.1);
    uv.x += (tear - 0.5) * 0.06 * uGlitch * step(0.55, tear);
    float text = texture2D(uMap, uv).r;
    // \u626B\u63CF\u7EBF\u3001\u5F80\u4E0A\u8D70\u7684\u4E00\u9053\u4EAE\u5E26\u3001\u7EC6\u6846\u4E0E\u56DB\u89D2\u7684\u6298\u89D2\u3002
    float scan = 0.82 + 0.18 * sin(vUv.y * 190.0 - uTime * 8.0);
    // \u8D1F\u6570\u7684 pow \u5728 D3D \u4E0A\u662F NaN\uFF08\u4F1A\u88AB bloom \u6655\u6EE1\u5168\u5C4F\uFF09\uFF0C\u5E73\u65B9\u90FD\u5199\u6210\u76F8\u4E58\u3002
    float sweepAt = (fract(vUv.y - uTime * 0.22) - 0.5) * 7.0;
    float sweep = exp(-sweepAt * sweepAt) * 0.35;
    vec2 edge = min(vUv, 1.0 - vUv) * vec2(uAspect, 1.0);
    float frame = 1.0 - smoothstep(0.006, 0.016, min(edge.x, edge.y));
    float corner = step(min(edge.x, edge.y), 0.035) * step(max(edge.x, edge.y), 0.12);
    float fill = 0.07 + 0.06 * (1.0 - vUv.y);
    float flicker = 0.9 + 0.1 * hHash(floor(uTime * 14.0));
    float intensity = (text * 1.35 + frame * 0.5 + corner * 0.6 + fill) * scan * flicker + sweep * (0.15 + text * 0.4);
    gl_FragColor = vec4(uColor * intensity * uLevel * (1.0 - 0.4 * uGlitch), 1.0);
    #include <tonemapping_fragment>
    #include <colorspace_fragment>
}
`,U2=`
uniform vec3 uColor;
uniform float uLevel;
uniform float uTime;
varying vec2 vUv;
void main() {
    // \u5149\u675F\uFF1A\u8D8A\u5F80\u4E0A\u8D8A\u6DE1\uFF0C\u4E2D\u95F4\u4EAE\u4E24\u8FB9\u6DE1\uFF0C\u51E0\u6761\u5F80\u4E0A\u6D41\u7684\u7EC6\u7EB9\u3002
    float across = max(0.0, 1.0 - abs(vUv.x - 0.5) * 2.0);
    float streak = 0.75 + 0.25 * sin(vUv.x * 40.0 + uTime * 1.3) * sin(vUv.y * 9.0 - uTime * 3.0);
    float alpha = pow(across, 1.5) * (0.35 + 0.65 * (1.0 - vUv.y)) * streak;
    gl_FragColor = vec4(uColor * alpha * 0.3 * uLevel, 1.0);
    #include <tonemapping_fragment>
    #include <colorspace_fragment>
}
`,kx=i=>(i.transparent=!0,i.depthWrite=!1,i.blending=$t,i.side=wn,i),pu=class{group=new nt;canvas=$n(Hx.width,Hx.height);texture;panel;beam;geometries=[];key="";switchElapsed=zo;pending=null;constructor(e,t,n){this.group.name="Hologram",this.texture=new Qt(this.canvas),this.texture.colorSpace=In,this.texture.anisotropy=4,this.panel=e.track(kx(new at({vertexShader:zx,fragmentShader:O2,uniforms:{uMap:{value:this.texture},uColor:{value:new re},uTime:{value:0},uLevel:{value:1},uGlitch:{value:0},uAspect:{value:n.width/n.height}}}))),this.panel.name="machi:glow:hologram";let r=new Fe(n.width,n.height),s=new Ae(r,this.panel);s.name="Hologram/panel",s.position.copy(n.position),s.rotation.y=n.rotationY,s.renderOrder=4,this.beam=e.track(kx(new at({vertexShader:zx,fragmentShader:U2,uniforms:{uColor:{value:new re},uLevel:{value:1},uTime:{value:0}}})));let o=n.position.y-n.height/2,a=new Dt,l=n.width/2,c=.08,h=o-t.y;a.setAttribute("position",new tt([-c,0,0,c,0,0,l,h,0,-l,h,0],3)),a.setAttribute("uv",new tt([0,0,1,0,1,1,0,1],2)),a.setIndex([0,1,2,0,2,3]);let d=new Ae(a,this.beam);d.name="Hologram/beam",d.position.copy(t),d.rotation.y=n.rotationY,d.renderOrder=3,this.geometries.push(r,a),this.group.add(d,s)}setText(e,t,n){let r=`${e.label}|${e.text}|${t.stack}|${t.weight}`;r!==this.key&&(this.key=r,n?(this.paint(e,t),this.switchElapsed=zo,this.pending=null):(this.pending={text:e,font:t},this.switchElapsed=0))}invalidate(){this.key=""}paint(e,t){let n=Mn(this.canvas),{width:r,height:s}=this.canvas;n.clearRect(0,0,r,s),n.fillStyle="#000000",n.fillRect(0,0,r,s),n.fillStyle="#ffffff",n.textBaseline="middle",n.textAlign="left",n.font=hn({stack:'ui-monospace, "Cascadia Mono", Consolas, monospace',weight:700},s*.1),n.globalAlpha=.75,n.fillText(`\u25B8 ${e.label}`,r*.05,s*.14),n.globalAlpha=1,n.textAlign="center";let o=r*.88,a=s*.3;n.font=hn(t,a);let l=Ds(n,e.text,o,2);l.length>1&&(a=s*.28,n.font=hn(t,a),l=Ds(n,e.text,o,2)),l.length===1&&(a=jt(n,t,l[0],o,a));let c=s*.58;l.forEach((h,d)=>{let u=c+(d-(l.length-1)/2)*a*1.18;n.fillText(h,r/2,u)}),this.texture.needsUpdate=!0}update(e){let t=0;if(this.switchElapsed<zo){this.switchElapsed+=e.staticMode?zo:Math.max(e.delta,1/120);let s=Math.min(1,this.switchElapsed/zo);s>=.4&&this.pending&&(this.paint(this.pending.text,this.pending.font),this.pending=null),t=s>=1?0:Math.sin(Math.PI*s)}let n=e.staticMode?0:e.time,r=this.panel.uniforms;r.uTime.value=n,r.uLevel.value=e.level,r.uGlitch.value=t,r.uColor.value.copy(e.color),this.beam.uniforms.uTime.value=n,this.beam.uniforms.uLevel.value=e.level,this.beam.uniforms.uColor.value.copy(e.color)}get busy(){return this.switchElapsed<zo}dispose(){this.texture.dispose(),this.geometries.forEach(e=>e.dispose())}};var H2=/[\p{Script=Han}\p{Script=Hiragana}\p{Script=Katakana}\p{Script=Hangul}]/u,Wx="#130f19",z2=i=>{let e=i.replace(/\s+/g,""),t=Array.from(e);return t.length===0?{mode:"stack",glyphs:[]}:H2.test(e)||t.length<=7?{mode:"stack",glyphs:t.length>8?[...t.slice(0,7),"\u2026"]:t}:{mode:"rotate",text:i.trim()}},Vx=(i,e,t,n,r,s)=>{i.beginPath(),i.roundRect(e,t,n,r,s)},k2=(i,e,t)=>{let{x:n,y:r,width:s,height:o}=e,a=Math.min(s,o);if(t.kind==="neon"){i.fillStyle=Wx,i.fillRect(n,r,s,o),i.save(),i.shadowColor=t.border,i.shadowBlur=a*.05,i.strokeStyle=t.border,i.lineWidth=Math.max(2,a*.025);let c=a*.06;Vx(i,n+c,r+c,s-c*2,o-c*2,a*.06),i.stroke(),i.restore();return}i.fillStyle=t.background,i.fillRect(n,r,s,o),i.fillStyle="rgba(0, 0, 0, 0.16)",i.fillRect(n,r,s,o),i.strokeStyle=t.ink,i.globalAlpha=.55,i.lineWidth=Math.max(2,a*.02);let l=a*.05;Vx(i,n+l,r+l,s-l*2,o-l*2,a*.04),i.stroke(),i.globalAlpha=1},Ns=(i,e,t,n,r,s)=>{if(s.kind==="neon"){i.save(),i.shadowColor=s.color,i.shadowBlur=r*.25,i.fillStyle=s.color,i.fillText(e,t,n),i.restore(),Is(i,e,t,n,s.color,r*.07);return}i.fillStyle=s.ink,i.fillText(e,t,n)},zf=(i,e,t)=>{let{x:n,y:r,width:s,height:o}=e;i.save(),i.beginPath(),i.rect(n,r,s,o),i.clip(),k2(i,e,t.style),i.textAlign="center",i.textBaseline="middle";let a={...t.font,weight:800},l=t.caption?Math.min(s,o)*.22:0;if(t.vertical){let c=z2(t.text),h=r+o*.07,d=o*.86-l;if(c.mode==="stack"){let u=Math.max(1,c.glyphs.length),f=d/u,p=Math.min(s*.7,f*.86);i.font=hn(a,p),c.glyphs.forEach((x,g)=>Ns(i,x,n+s/2,h+f*(g+.5),p,t.style))}else{i.save(),i.translate(n+s/2,h+d/2),i.rotate(Math.PI/2);let u=jt(i,a,c.text,d*.94,s*.62);Ns(i,c.text,0,0,u,t.style),i.restore()}if(t.caption){let u=jt(i,{...t.font,weight:700},t.caption,s*.84,l*.7);Ns(i,t.caption,n+s/2,r+o*.93-l/2,u,t.style)}}else{let c=jt(i,a,t.text,s*.84,o*.66);Ns(i,t.text,n+s/2,r+o*.53,c,t.style)}i.restore()},G2=(i,e,t,n,r)=>{i.save(),i.shadowColor=r,i.shadowBlur=n*.18,i.strokeStyle=r,i.lineWidth=n*.07,i.lineJoin="round",i.lineCap="round";let s=t-n*.42;i.beginPath(),i.moveTo(e-n*.38,s),i.lineTo(e+n*.38,s),i.lineTo(e,t+n*.05),i.closePath(),i.moveTo(e,t+n*.05),i.lineTo(e,t+n*.38),i.moveTo(e-n*.2,t+n*.4),i.lineTo(e+n*.2,t+n*.4),i.stroke(),i.beginPath(),i.arc(e+n*.08,s+n*.14,n*.07,0,Math.PI*2),i.stroke(),i.restore()},Xx=(i,e,t)=>{let{x:n,y:r,width:s,height:o}=e;i.save(),i.beginPath(),i.rect(n,r,s,o),i.clip(),i.fillStyle=Wx,i.fillRect(n,r,s,o),G2(i,n+o*.6,r+o*.5,o*.8,t.glass);let a=o*.7,l=n+s-a*.75;i.textAlign="center",i.textBaseline="middle";let c=o*.36;i.font=hn({...t.font,weight:800},c),Ns(i,"\u9152",l,r+o*.29,c,{kind:"neon",color:t.mark,border:t.mark}),Ns(i,"\u5427",l,r+o*.71,c,{kind:"neon",color:t.mark,border:t.mark});let h=n+o*1.15,d=l-a*.55,u=jt(i,t.font,t.title,d-h,o*.6);Ns(i,t.title,(h+d)/2,r+o*.54,u,{kind:"neon",color:t.neon,border:t.neon}),i.restore()};var V2=[["\u7FA9\u9AD4\u8A3A\u6240","CYBER CLINIC"],["\u591C\u7E3D\u6703","NIGHT CLUB"],["\u9EBB\u96C0\u9928"],["\u8DCC\u6253"],["\u5927\u62BC"],["\u65C5\u9928","HOTEL"],["\u7259\u79D1","DENTAL"],["\u96FB\u8166\u7DAD\u4FEE"],["\u9AEE\u5ECA"],["\u627E\u63DB\u5E97"],["\u7FA9\u80A2"],["\u6851\u62FF"]],W2=["\u51B0\u5BA4","\u9B5A\u86CB\u7C89","\u5361\u62C9OK","\u7576\u8216","\u7DB2\u5427","\u96C0\u9928","\u71D2\u81D8","\u6DBC\u8336","\u96FB\u5B50\u7159","\u8A18\u61B6\u4EA4\u6613"],mu=["#ff4fb0","#3fe8ff","#ffb547","#57ff9a","#ff5a4a","#b38bff"],Yx=[["#f4efe2","#c8282c"],["#ffd23f","#1c1c1c"],["#d8262c","#fff4d6"],["#1f6fd1","#ffffff"],["#18a058","#ffffff"]],Kx={fine:300,shop:220},gu=2048,Os=6,nl=[{group:0,beat:0},{group:0,beat:1},{group:0,beat:2},{group:1,beat:1},{group:2,beat:2}],X2=i=>{let e=i.map((o,a)=>({...o,index:a})).sort((o,a)=>a.height-o.height),t=new Array(i.length),n=Os,r=Os,s=0;return e.forEach(o=>{n+o.width+Os>gu&&(n=Os,r+=s+Os,s=0),t[o.index]={x:n,y:r,width:o.width,height:o.height},n+=o.width+Os,s=Math.max(s,o.height)}),{rects:t,height:Math.ceil((r+s+Os)/4)*4}},Y2=(i,e,t)=>{let n=new Fe(i.width,i.height),r=n.getAttribute("uv"),s=e.x/gu,o=(e.x+e.width)/gu,a=1-e.y/t,l=1-(e.y+e.height)/t;for(let c=0;c<r.count;c+=1)r.setXY(c,s+r.getX(c)*(o-s),l+r.getY(c)*(a-l));return n.rotateY(i.rotationY),n.translate(i.position.x,i.position.y,i.position.z),n},K2=(i,e,t)=>{let n=i.kind==="line"?e[i.index]:void 0;return n?.translation?.trim()?`\u25C6 ${n.translation.trim()}   `:`\u266A ${t.title||"KOWLOON"}${t.artist?` \u2014 ${t.artist}`:""}   \u25C6   \u4E5D\u9F8D\u57CE\u5BE8   \u25C6   OPEN ALL NIGHT   \u25C6   `},xu=class{constructor(e,t,n,r){this.blend=t;this.seed=r;this.group.name="Signs";let{screen:s,ticker:o,hologram:a}=n;this.screen=new is(e,t,s.width,s.height),this.group.add(this.screen.createFace(s.position,s.rotationY,"Bar/screen")),this.ticker=new ns(e,t,o.width,o.height,9),this.group.add(this.ticker.createFace(o.position,o.rotationY,"Bar/ticker")),this.hologram=new pu(e,a.base,a.panel),this.group.add(this.hologram.group);let l=Gn(`kowloon:signs:${r}`),c=[...V2],h=[...W2],d=y=>y.splice(Math.floor(l()*y.length),1)[0],u=()=>{let y=mu[Math.floor(l()*mu.length)];return{kind:"neon",color:y,border:l()<.5?y:mu[Math.floor(l()*mu.length)]}},f=()=>{let[y,S]=Yx[Math.floor(l()*Yx.length)];return{kind:"box",background:y,ink:S}},p=[];p.push({placement:n.barSign,group:0,fine:!0,paint:(y,S)=>Xx(y,this.rectOf(0),{font:S.font,title:S.song.title||S.song.album||"KOWLOON",neon:S.palette.neon,glass:"#3fe8ff",mark:"#ff4fb0"})}),n.boards.forEach(y=>{let S=p.length;if(y.role==="artist"){p.push({placement:y,group:0,fine:!0,paint:(b,w)=>{let P="#f4efe2",L=Xa(Wn(w.palette.brand[0],.62,.3,.46),P,4.5);zf(b,this.rectOf(S),{font:w.font,text:w.song.artist||w.song.album||w.song.title||"\u6B4C\u624B",vertical:!0,style:{kind:"box",background:P,ink:L}})}});return}let v,A,T;y.role==="billboard"?(v="\u4E5D\u9F8D\u57CE\u5BE8",T={kind:"neon",color:"#ff4a5a",border:"#3fe8ff"}):y.role==="stall"?(v="\u5927\u724C\u6A94",T={kind:"box",background:"#f3ead6",ink:"#c6282c"}):y.vertical?([v,A]=d(c),T=l()<.55?u():f()):(v=d(h),T=l()<.6?u():f());let R=y.role==="shop"&&T.kind==="neon"&&l()<.45?1+Math.floor(l()*2):0;p.push({placement:y,group:R,fine:y.role==="billboard",paint:b=>zf(b,this.rectOf(S),{font:{stack:this.content.font.stack,weight:800},text:v,vertical:y.vertical,style:T,caption:A})})});let x=X2(p.map(y=>{let S=y.fine?Kx.fine:Kx.shop;return{width:Math.round(y.placement.width*S),height:Math.round(y.placement.height*S)}}));this.entries=p.map((y,S)=>({...y,rect:x.rects[S]})),this.canvas=$n(gu,x.height),this.texture=new Qt(this.canvas),this.texture.colorSpace=Gt,this.texture.anisotropy=8,this.atlasMaterials=nl.map(y=>{let S=e.track(new Ct({map:this.texture}));return S.name=`machi:glow:neon${y.group}-${y.beat}`,S});let g=nl.map(()=>[]),m=0;this.entries.forEach(y=>{let S=y.group===0?m++%3:nl.findIndex(v=>v.group===y.group);g[S].push(Y2(y.placement,y.rect,x.height))}),this.atlasMaterials.forEach((y,S)=>{let v=g[S];if(v.length===0)return;let A=Bo(v,!1);v.forEach(b=>b.dispose()),this.geometries.push(A);let T=new Ae(A,y),R=nl[S];T.name=`Neon/${R.group}-${R.beat}`,this.group.add(T)})}blend;seed;group=new nt;screen;ticker;hologram;canvas;texture;atlasMaterials;entries;geometries=[];content=null;boardTarget=null;lines=[];tickerDirty=!0;rectOf(e){return this.entries[e].rect}setContent(e){this.content=e;let t=Mn(this.canvas);t.clearRect(0,0,this.canvas.width,this.canvas.height),this.entries.forEach(o=>o.paint(t,e)),this.texture.needsUpdate=!0;let{palette:n,song:r,font:s}=e;this.screen.setContent({palette:n,font:s,measure:Io(s),matchers:Oo(e.theme.wordColors),cardTitle:`\u266A ${r.title||"KOWLOON"}`,cardSubtitle:r.artist||r.album||""}),this.ticker.invalidate(),this.hologram.invalidate(),this.tickerDirty=!0}showBoard(e,t,n,r=!0){this.lines=t,this.boardTarget=e,this.screen.show(e,t,n,r),this.tickerDirty=!0;let s=this.content;if(s){let o=Gx(r?e:{kind:"card"},t,s.song);this.hologram.setText(o,s.font,n)}}preheat(e,t,n){this.screen.preheat(e,t,n)}update(e){let t=this.content;if(!t)return;this.screen.update(e);let n=this.screen.chorus;this.tickerDirty&&this.boardTarget&&(this.tickerDirty=!1,this.ticker.setText(K2(this.boardTarget,this.lines,t.song),t.font)),this.ticker.update({delta:e.delta,staticMode:e.staticMode,speed:.8+.4*n,audio:e.audio});let r=Math.pow(e.artificial,1.4)*(1+.1*n),s=r*(.93+.07*e.flicker),o=(l,c)=>{if(e.staticMode)return r;let h=Pi(e.ambientTime+c,`${this.seed}:${l}`,1.8);return r*(h<1?.12+.3*(h-.5):1)},a=[s,o("neonA",1.3),o("neonB",3.7)];this.atlasMaterials.forEach((l,c)=>{let h=nl[c];l.color.setScalar(a[h.group]*kn(e.beat,h.beat))}),this.hologram.update({time:e.ambientTime,delta:e.delta,staticMode:e.staticMode,level:(.3+.7*(1-e.daylight))*(.9+.1*e.flicker)*(1+.15*n),color:this.blend.get("holo")})}get busy(){return this.screen.busy||this.hologram.busy}dispose(){this.screen.dispose(),this.ticker.dispose(),this.hologram.dispose(),this.texture.dispose(),this.geometries.forEach(e=>e.dispose())}};var ct=(i,e,t)=>new _(i,e,t),qx=(i,e=0)=>{let[t,n]=[Math.min(i.wall,i.tip),Math.max(i.wall,i.tip)],r=Nf/2+e;return i.axis==="x"?new pn(ct(t-e,i.y0-e,i.at-r),ct(n+e,i.y1+e,i.at+r)):new pn(ct(i.at-r,i.y0-e,t-e),ct(i.at+r,i.y1+e,n+e))},Zx=()=>[new pn(ct(lt.x-lt.width/2-.25,lt.y-lt.height/2-.25,-1.9),ct(lt.x+lt.width/2+.25,lt.y+lt.height/2+.1,-1)),new pn(ct(ci.x0-.3,ci.y0-.5,ci.z-.6),ct(ci.x1+.3,ci.y1+.3,ci.z+.6))],jx=()=>new pn(ct(lt.x-lt.width/2-.4,lt.y-lt.height/2-.3,lt.z-.2),ct(lt.x+lt.width/2+.4,lt.y+lt.height/2+1.2,lt.z+1.6)),q2=i=>{let e=Bn.half,t=Yi(i.toon("concrete"),-e,e,-e,e,Pt.ground,"Surface/alley"),n=Pe("Base/Surfaces",t);n.userData.dynamic=!0;let r=i.toon("drain"),s=i.toon("curb"),o=[];Xn.filter(l=>l.name.startsWith("L")).forEach(l=>{let c=Math.max(l.z0,-1.8);l.z1<=c||(o.push(B(r,l.x1,l.x1+.22,0,Pt.ground+.004,c,l.z1,{radius:0,name:"Drain"})),o.push(B(s,l.x1+.22,l.x1+.28,0,Pt.ground+.05,c,l.z1,{radius:.01,name:"Curb"})))});let a=Le(new wt(.32,.32,.02,20),i.toon("darkMetal"),{name:"Manhole",castShadow:!1});return a.position.set(1.6,Pt.ground+.01,4.1),o.push(a),{base:Pe("Base",No(i),Pe("Base/Alley",...o),n),surface:t,manhole:a.position.clone()}},Z2=i=>{let e=i.toon("shutter"),t=i.toon("shutterDark"),n=i.toon("windowFrame"),r=i.toon("windowDark"),s=[],o=m=>{let y=Xn.find(S=>S.name===m);return m.startsWith("L")?y.x1:y.z1},a=(m,y,S,v,A=0)=>{s.push(B(t,m-.05,y+.05,v,v+.28,S,S+.2,{radius:.02,name:"ShutterBox"}));for(let T=A;T<v-.05;T+=.16)s.push(B(T%.32<.16?e:t,m,y,T,Math.min(v,T+.15),S,S+.04,{radius:0,name:"Shutter"}))},l=(m,y,S,v,A=0)=>{s.push(B(t,S,S+.2,v,v+.28,m-.05,y+.05,{radius:.02,name:"ShutterBox"}));for(let T=A;T<v-.05;T+=.16)s.push(B(T%.32<.16?e:t,S,S+.04,T,Math.min(v,T+.15),m,y,{radius:0,name:"Shutter"}))},c=(m,y,S,v=2.3)=>{s.push(B(r,S,S+.03,0,v,m,y,{radius:0,name:"Door"})),s.push(B(n,S,S+.08,0,v+.1,m-.07,m,{radius:.01,name:"Jamb"})),s.push(B(n,S,S+.08,0,v+.1,y,y+.07,{radius:.01,name:"Jamb"})),s.push(B(n,S,S+.08,v,v+.12,m-.07,y+.07,{radius:.01,name:"Jamb"}))},h=(m,y,S,v)=>{s.push(B(i.glow(v),S,S+.02,.45,2.3,m,y,{radius:0,name:"ShopGlow"}));let A=Math.max(1,Math.round((y-m)/.65));for(let T=0;T<=A;T+=1){let R=m+(y-m)*T/A;s.push(B(n,S,S+.07,.45,2.3,R-.03,R+.03,{radius:.01,name:"Mullion"}))}s.push(B(n,S,S+.08,0,.45,m-.03,y+.03,{radius:.01,name:"Kick"})),s.push(B(n,S,S+.08,2.3,2.42,m-.03,y+.03,{radius:.01,name:"Head"}))};a(-2.9,-1.7,o("B0"),2.45);let d=o("B0b");s.push(B(i.glow("cafe"),-1.5,-.42,.4,2.4,d,d+.02,{radius:0,name:"ShopGlow"})),s.push(B(n,-1.56,-.36,0,.4,d,d+.08,{radius:.01,name:"Kick"})),s.push(B(n,-1.56,-.36,2.4,2.55,d,d+.08,{radius:.01,name:"Head"})),[-1.53,-.96,-.39].forEach(m=>s.push(B(n,m-.03,m+.03,.4,2.4,d,d+.07,{radius:.01,name:"Mullion"}))),s.push(B(r,-1.42,-1.04,.4,.95,d+.02,d+.035,{radius:0,name:"Booth"})),s.push(B(r,-.88,-.5,.4,.95,d+.02,d+.035,{radius:0,name:"Booth"}));let u=o("L1");c(-1.55,-.85,u),s.push(B(i.toon("rust"),u,u+.1,1.1,1.6,-.65,-.32,{radius:.01,name:"Mailbox"})),h(0,1.15,o("L2"),"pharmacy");let f=o("L3");s.push(B(i.glow("shopWarm"),f,f+.02,.02,.95,1.45,2.75,{radius:0,name:"ShopGlow"})),l(1.45,2.75,f,2.5,.95);let p=o("L4");c(3.05,3.7,p),h(3.9,4.4,p,"shopGlow"),c(4.8,5.5,o("L5"),2.2);let x=o("B2");s.push(B(r,5.3,5.95,0,2.4,x,x+.03,{radius:0,name:"Passage"})),s.push(B(n,5.22,5.3,0,2.5,x,x+.08,{radius:.01,name:"Jamb"})),s.push(B(i.glow("tube"),5.35,5.9,2.55,2.59,x,x+.06,{radius:.01,name:"Tube"}));let g=i.toon("wire");return Xn.filter(m=>m.name.startsWith("L")&&m.z1>-1.8).forEach(m=>{for(let y=m.z0+.1;y<m.z1-.3;y+=.7)s.push(br(g,ct(m.x1+.05,2.8,y),ct(m.x1+.05,2.8,Math.min(m.z1-.05,y+.7)),.06,.018))}),s.push(B(i.toon("ac"),u,u+.12,1.6,2.1,-.3,-.18,{radius:.01,name:"Meter"})),s.push(B(i.toon("ac"),-2.95,-2.6,2.55,2.85,o("B0"),o("B0")+.12,{radius:.01,name:"Meter"})),Pe("Shopfronts",...s)},j2=i=>{let e=i.toon("signBox"),t=i.toon("antenna"),n=[],r=[];return Ff.forEach((s,o)=>{let a=qx(s);n.push(B(e,a.min.x,a.max.x,a.min.y,a.max.y,a.min.z,a.max.z,{radius:.02,name:`Sign${o}`}));let l=Math.abs(s.tip-s.wall),c=Math.sign(s.tip-s.wall),h=(x,g)=>s.axis==="x"?ct(s.wall+c*x,g,s.at):ct(s.at,g,s.wall+c*x);n.push(At(t,h(0,s.y1+.45),h(l*.85,s.y1+.02),.015,{name:"Rod",castShadow:!1})),n.push(At(t,h(0,s.y1+.02),h(.06,s.y1+.02),.03,{name:"Rod",castShadow:!1}));let d=l-.08,u=s.y1-s.y0-.08,f=(s.wall+s.tip)/2,p=Nf/2+.004;r.push(s.axis==="x"?{position:ct(f,(s.y0+s.y1)/2,s.at+p),rotationY:0,width:d,height:u,vertical:s.vertical,role:s.role}:{position:ct(s.at+p,(s.y0+s.y1)/2,f),rotationY:Math.PI/2,width:d,height:u,vertical:s.vertical,role:s.role})}),{group:Pe("HangingSigns",...n),placements:r}},J2=i=>{let e=i.toon("antenna"),{x0:t,x1:n,z:r,y0:s,y1:o}=ci,a=Xn.find(h=>h.name==="B1").height+.03,l=[B(i.toon("signBox"),t,n,s,o,r-.1,r,{radius:.02,name:"Board"})];[t+.25,n-.25].forEach(h=>{l.push(B(e,h-.04,h+.04,a,s+.2,r-.14,r-.1,{radius:0,name:"Leg"})),l.push(At(e,ct(h,a,r-.7),ct(h,s+.1,r-.12),.02,{name:"Brace",castShadow:!1}))}),l.push(B(e,t,n,s+.05,s+.1,r-.16,r-.1,{radius:0,name:"Rail"}));let c={position:ct((t+n)/2,(s+o)/2,r+.004),rotationY:0,width:n-t-.06,height:o-s-.06,vertical:!1,role:"billboard"};return{group:Pe("Billboard",...l),placement:c}},Q2=i=>{let e=i.toon("stallGreen"),t=i.toon("chrome"),{x0:n,x1:r,z0:s,z1:o,counter:a,back:l,canopy:c}=sr,h=[B(e,n,r,0,a,s,o,{radius:.03,name:"Kiosk"}),B(t,n-.04,r+.04,a,a+.04,s-.04,o+.08,{radius:.01,name:"Top"}),B(e,n,r,a,l,s,s+.06,{radius:.01,name:"Back"}),B(e,n,n+.05,a,l,s,o,{radius:.01,name:"Side"}),B(e,r-.05,r,a,l,s,o,{radius:.01,name:"Side"}),B(i.toon("slab"),n+.1,r-.1,1.55,1.58,s+.06,s+.3,{radius:0,name:"Shelf"})],d={x0:n+.2,x1:r-.2,y0:c+.12,y1:c+.52};h.push(B(i.toon("signBox"),d.x0,d.x1,d.y0,d.y1,s-.1,s-.02,{radius:.015,name:"Board"})),[d.x0+.15,d.x1-.15].forEach(b=>h.push(B(t,b-.02,b+.02,l,d.y0,s-.08,s-.04,{radius:0,name:"BoardPost"})));let u=new nt;u.name="Tarp";let f=8,p=r-n+.3,x=o-s+.9;for(let b=0;b<f;b+=1){let w=Le(new ri(p/f,.025,x),i.toon(b%2?"tarpWhite":"tarpRed"),{name:"Tarp"});w.position.set(-p/2+(b+.5)*(p/f),0,x/2),u.add(w)}u.position.set((n+r)/2,c,s-.1),u.rotation.x=.2,h.push(u);let g=s-.1+x*Math.cos(.2)-.06,m=c-x*Math.sin(.2);[n-.1,r+.1].forEach(b=>h.push(pt(t,.025,m,[b,0,g],{name:"Pole",segments:6})));let y=ct((n+r)/2+.2,m-.35,(o+g)/2);h.push(pt(i.toon("wire"),.006,.3,[y.x,y.y+.05,y.z],{name:"Cord",segments:4}));let S=Le(new gi(.07,10,8),i.glow("stallBulb"),{name:"Bulb",castShadow:!1});S.position.copy(y),h.push(S);let v=ct(n+.5,a+.04,(s+o)/2+.1);h.push(pt(i.toon("darkMetal"),.2,.08,[v.x,v.y,v.z],{name:"Burner",segments:12}));let A=Le(new gi(.24,14,6,0,Math.PI*2,Math.PI*.62,Math.PI*.38),i.toon("darkMetal"),{name:"Wok"});A.position.set(v.x,v.y+.32,v.z),h.push(A),h.push(pt(t,.2,.36,[r-.45,a+.04,(s+o)/2],{name:"Pot",segments:14}));let T=Ix;h.push(Me(i.toon("table"),[.85,.04,.85],[T.x,.7,T.z],{radius:.01,name:"Table"})),[[-.36,-.36],[.36,-.36],[-.36,.36],[.36,.36]].forEach(([b,w])=>h.push(Me(t,[.03,.7,.03],[T.x+b,0,T.z+w],{radius:0,name:"TableLeg"}))),[[-.68,.1],[.68,-.05],[.05,.7],[-.1,-.68]].forEach(([b,w],P)=>{h.push(pt(i.toon(P%3===2?"stoolBlue":"plastic"),.15,.42,[T.x+b,0,T.z+w],{name:"Stool",segments:10,radiusTop:.13}))});let R={position:ct((d.x0+d.x1)/2,(d.y0+d.y1)/2,s-.016),rotationY:0,width:d.x1-d.x0-.06,height:d.y1-d.y0-.06,vertical:!1,role:"stall"};return{group:Pe("Stall",...h),placement:R,bulb:y,wok:v.clone().setY(a+.45)}},$2=i=>{let{x:e,z:t,height:n,lampArm:r,lampY:s}=tl,o=i.toon("antenna"),a=[pt(i.toon("pole"),.12,n,[e,0,t],{name:"Pole",radiusTop:.085,segments:10})],l=[n-.35,n-.8],c=[];l.forEach(d=>{a.push(B(o,e-.05,e+.05,d-.05,d+.05,t-.65,t+.65,{radius:0,name:"Crossarm"})),[-.55,-.2,.2,.55].forEach(u=>{a.push(pt(i.toon("ac"),.03,.09,[e,d+.05,t+u],{name:"Insulator",segments:6})),c.push(ct(e,d+.12,t+u))})}),a.push(pt(i.toon("tank"),.24,.62,[e+.3,n-2.2,t],{name:"Transformer",segments:12})),a.push(B(o,e+.05,e+.1,n-2,n-1.9,t-.04,t+.04,{radius:0,name:"Bracket"}));let h=ct(e-.05,s+.12,t+r);return a.push(At(o,ct(e,s-.15,t+.1),ct(h.x,h.y+.08,h.z-.2),.03,{name:"LampArm"})),a.push(B(i.toon("darkMetal"),h.x-.13,h.x+.13,h.y,h.y+.1,h.z-.26,h.z+.26,{radius:.03,name:"LampHead"})),a.push(B(i.glow("lampHead"),h.x-.09,h.x+.09,h.y-.02,h.y,h.z-.2,h.z+.2,{radius:0,name:"LampLens"})),{group:Pe("Pole",...a),lampHead:h.clone().setY(h.y-.04),anchors:c}},eA=(i,e,t)=>{let n=i.toon("wire"),r=[],s=Xn.find(l=>l.name==="B1"),o=Xn.find(l=>l.name==="B2"),a=Xn.find(l=>l.name==="L1");e.slice(0,4).forEach((l,c)=>{let h=c<2?ct(3.4+c*.5,s.height+.2,s.z1-.3-c*.4):ct(o.x0+.4+c*.2,o.height+.15,o.z1-.2);r.push(br(n,l,h,.15+t()*.15,.013))}),e.slice(4).forEach((l,c)=>{let h=ct(a.x1,a.height-.25-c*.12,a.z0+.4+c*.25);r.push(br(n,l,h,.3+t()*.2,.013))});for(let l=0;l<11;l+=1){let c=-1.6+t()*4.4,h=ct(Lx(c),3.3+t()*2.8,c),d=-2.9+t()*2.5,u=ct(d,3.3+t()*2.7,d<-1.6?-1.8:-2.05);r.push(br(n,h,u,.12+t()*.35,.011))}return Pe("Cables",...r)},tA=(i,e)=>{let t=[],{x:n,z:r}=Dx;t.push(B(i.toon("vendingBody"),n-.34,n+.34,0,1.8,r-.32,r+.28,{radius:.03,name:"Vending"})),t.push(B(i.glow("vending"),n-.27,n+.27,.75,1.65,r+.28,r+.3,{radius:0,name:"Vending/face"})),t.push(B(i.toon("windowDark"),n-.24,n+.24,.18,.4,r+.28,r+.31,{radius:.01,name:"Vending"}));let s=i.toon("crate");[[-3.45,5.75,0],[-3.45,5.75,.36],[-3,5.6,0]].forEach(([a,l,c])=>{t.push(Me(s,[.5,.36,.42],[a,c,l],{radius:.02,name:"Crate"}))});for(let a=0;a<4;a+=1){let l=Le(new gi(.22,10,8),i.toon("bag"),{name:"Bag"});l.scale.set(1,.75+e()*.2,.9),l.position.set(-3.05+e()*.25,.16,-.75+a*.24+e()*.1),t.push(l)}[[-3.1,4.25],[-3.1,3.95]].forEach(([a,l])=>{t.push(pt(i.toon("gas"),.13,.62,[a,Pt.ground,l],{name:"Gas",segments:10}))}),t.push(Me(i.toon("holoBase"),[.46,.24,.46],[gn.x,0,gn.z],{radius:.04,name:"Projector"})),t.push(pt(i.glow("holoLens"),.13,.03,[gn.x,.24,gn.z],{name:"Projector/lens",segments:14})),[[-2.75,4.75,"scooterA"],[-2.75,5.35,"scooterB"]].forEach(([a,l,c])=>{t.push(nA(i,c,ct(a,Pt.ground,l),Math.PI/2+(e()-.5)*.3))});let o=i.toon("crate");return t.push(Me(o,[1,.06,.6],[3.25,.55,3.55],{radius:.01,name:"Cart"})),t.push(Me(o,[1,.18,.04],[3.25,.61,3.27],{radius:.01,name:"Cart"})),t.push(Me(o,[1,.18,.04],[3.25,.61,3.83],{radius:.01,name:"Cart"})),t.push(At(o,ct(2.75,.62,3.3),ct(2.35,.8,3.3),.025,{name:"Cart"})),t.push(At(o,ct(2.75,.62,3.8),ct(2.35,.8,3.8),.025,{name:"Cart"})),[3.27,3.83].forEach(a=>{let l=Le(new wt(.22,.22,.05,14),i.toon("rubber"),{name:"Cart"});l.rotation.x=Math.PI/2,l.position.set(3.45,.24,a+(a<3.5?-.05:.05)),t.push(l)}),t.push(Me(o,[.04,.32,.04],[2.85,.24,3.55],{radius:0,name:"Cart"})),[[5.55,2.8,0],[5.55,2.8,.3],[5.15,2.75,0]].forEach(([a,l,c])=>{t.push(Me(i.toon("crateBlue"),[.42,.3,.32],[a,c,l],{radius:.02,name:"Crate"}))}),Pe("Props",...t)},nA=(i,e,t,n)=>{let r=i.toon(e),s=i.toon("rubber"),o=[B(r,-.42,.05,.22,.55,-.16,.16,{radius:.05,name:"Body"}),B(r,.05,.42,.18,.26,-.13,.13,{radius:.02,name:"Floor"}),B(r,.38,.48,.2,.85,-.17,.17,{radius:.04,name:"Shield"}),B(s,-.4,.02,.55,.64,-.13,.13,{radius:.04,name:"Seat"}),B(i.toon("chrome"),.45,.5,.85,.9,-.24,.24,{radius:.01,name:"Bar"})];[-.38,.5].forEach(l=>{let c=Le(new wt(.16,.16,.08,14),s,{name:"Wheel"});c.rotation.x=Math.PI/2,c.position.set(l,.16,0),o.push(c)});let a=Pe("Scooter",...o);return a.position.copy(t),a.rotation.y=n,a},Jx=(i,e)=>{let t=Gn(`kowloon:street:${e}`),n=q2(i),r=j2(i),s=J2(i),o=Q2(i),a=$2(i),l=eA(i,a.anchors,t),c=Z2(i),h=tA(i,t),d=[...c.children,...h.children].filter(u=>!(u instanceof Ae&&u.geometry instanceof xs)).map(u=>new pn().setFromObject(u));return{group:Pe("Street",n.base,c,r.group,s.group,o.group,a.group,l,h),surface:n.surface,signs:[...r.placements,s.placement,o.placement],lampHead:a.lampHead,stallBulb:o.bulb,wok:o.wok,manhole:n.manhole,signBoxes:Ff.map(u=>qx(u,.08)),footing:d}},Qx=()=>{let i=Bn.half,e=[];return[-i,i].forEach(t=>[-i,i].forEach(n=>{e.push(ct(t,0,n)),(n<0||t<0)&&e.push(ct(t,-Bn.depth,n))})),Xn.forEach(t=>{e.push(ct(t.x0,t.height+.3,t.z0),ct(t.x1,t.height+.3,t.z0),ct(t.x0,t.height+.3,t.z1))}),e.push(ct(ci.x0,ci.y1+.1,ci.z),ct(ci.x1,ci.y1+.1,ci.z)),e.push(ct(tl.x,tl.height+.1,tl.z)),e};var iA={wallA:"#6b6660",wallB:"#7a6e62",wallC:"#5d666e",wallD:"#857a6b",wallE:"#6e6a73",slab:"#4c4a47",stain:"#3f3a36",windowFrame:"#383c43",windowDark:"#1c222b",cage:"#5a6068",rust:"#7a4a33",ac:"#c6c4bb",acGrille:"#55595e",pipe:"#666a70",bamboo:"#b9a06a",plant:"#4f8a46",roofTar:"#3a393b",tank:"#557282",antenna:"#2b2f35",shutter:"#8d9095",shutterDark:"#62656a",drain:"#1d2026",barFrame:"#25222a",barFloor:"#2a2426",barWall:"#2d2533",counter:"#3b2620",counterTop:"#6b4a3a",chrome:"#aab1b9",stool:"#c2384a",jukebox:"#8a2f3c",signBox:"#1d1a22",screenFrame:"#26282d",stallGreen:"#2e6a55",tarpRed:"#c8423a",tarpWhite:"#efe9df",table:"#d9d3c5",plastic:"#d23a3a",stoolBlue:"#2f6fc0",crate:"#8a6a45",crateBlue:"#2f6fb0",scooterA:"#c43c3c",scooterB:"#e3dfd2",bag:"#22282a",gas:"#c9452f",holoBase:"#2b2f36",neonPink:"#ff4fb0",neonCyan:"#3fe8ff",neonAmber:"#ffb547",shopGlow:"#d6ecff",cafeLight:"#ffd2a0",cityGlow:"#5a4688",pharmacy:"#c9ffe0",tube:"#c8f4ff",lampCool:"#e2f2ff"},rA=(i,e,t)=>({...iA,barBack:Wn(t.brand[0],.7,.55,.66),barLight:Qr("#ff9fd0",t.interiorLight,.45),holo:Qr("#62f2ff",t.led,.3)}),sA={barBacklight:{key:"barBack",level:1.2},barStrip:{key:"neonCyan",level:1.6},barWindow:{key:"barLight",level:.9},pendant:{key:"interiorLight",level:2},jukebox:{key:"neonAmber",level:1.5},shopGlow:{key:"shopGlow",level:.72},cafe:{key:"cafeLight",level:.8},stripPink:{key:"neonPink",level:1.3},stripCyan:{key:"neonCyan",level:1.3},pharmacy:{key:"pharmacy",level:.72},shopWarm:{key:"interiorLight",level:.9},tube:{key:"tube",level:1.5},stallBulb:{key:"interiorLight",level:2.6},lampHead:{key:"lampCool",level:3},vending:{key:"vendingLight",level:.75},holoLens:{key:"holo",level:2.2}},oA=i=>Xn.find(e=>e.name===i),aA=()=>{let i=e=>{let t=e.map(oA);return{x0:Math.min(...t.map(n=>n.x0)),z0:Math.min(...t.map(n=>n.z0)),x1:Math.min(...t.map(n=>n.x1)),z1:Math.max(...t.map(n=>n.z1)),y:Math.min(...t.map(n=>n.height))}};return[i(["L0","L1","L2"]),i(["L3","L4","L5"]),{...i(["B0","B0b"]),x0:-3,x1:-.3,z1:-2.05},i(["B1"])]},lA=i=>{let e=Math.min(1,Math.max(0,(.65-i)/.45));return e*e*(3-2*e)},kf=class{constructor(e){this.context=e;let{materials:t,blend:n,geometryCache:r}=e,s=e.song.seed,o=Gn(`kowloon:${s}`);t.defineGlows(sA),this.root.name="Kowloon";let a=yr(r,()=>{let u=Jx(t,s);return{street:u,blocks:Ux(t,s,Zx(),[...u.signBoxes,jx()],u.footing),bar:Nx(t,s)}}),{street:l,blocks:c,bar:h}=a;this.windows=c.litWindows,this.world.name="Kowloon/world",this.world.add(l.group,c.group,h.group),this.world.traverse(u=>{if(!(u instanceof Ae)||Array.isArray(u.material))return;let f=u.material.name.startsWith("machi:glow"),p=u.name==="Body"||u.name.startsWith("Sign");(f||p)&&u.layers.enable(Dn)}),this.surfaces={road:[],lot:[l.surface]},this.puddles={offset:[o()*80-40,o()*80-40],amount:.5+o()*.25},Bs(this.world),this.signs=new xu(t,n,{screen:{position:new _(lt.x,lt.y,lt.z),rotationY:0,width:lt.width,height:lt.height},ticker:{position:new _(Yn.x,Yn.y,Yn.z),rotationY:0,width:Yn.width,height:Yn.height},barSign:{position:new _(sn.x,sn.y,sn.z),rotationY:0,width:sn.width,height:sn.height},boards:l.signs,hologram:{base:new _(gn.x,.27,gn.z),panel:{position:new _(gn.x,gn.y,gn.z),rotationY:gn.rotationY,width:gn.width,height:gn.height}}},s),this.signs.group.traverse(u=>{u instanceof Ae&&u.layers.enable(Dn)}),this.lights=new fu(n,t,l.lampHead,l.stallBulb),this.steam=new ts(t,n,[{position:l.wok,puffs:5,period:2.6,size:.45},{position:l.manhole.clone().setY(Pt.ground+.02),puffs:6,period:4.4,size:.85}]),this.lightCones=new es(t,n,[{apex:l.lampHead,target:new _(l.lampHead.x-.25,Pt.ground,l.lampHead.z+.1),radius:1.3,gain:1}],"lampCool"),this.root.add(this.world,this.signs.group,this.lights.group,this.steam.mesh,this.lightCones.mesh);let d=[...c.drips];for(let u=sr.x0;u<=sr.x1+.1;u+=.45)d.push({x:u+(o()-.5)*.1,z:sr.z1+.62,from:1.95,to:Pt.ground,period:1+o()*1.4,phase:o()});for(let u=sn.x-sn.width/2;u<sn.x+sn.width/2;u+=.6)d.push({x:u+o()*.2,z:Bt.front+.12,from:sn.y-sn.height/2-.08,to:Pt.ground,period:1.3+o()*1.8,phase:o()});this.weather={half:Bn.half,groundY:Pt.ground,roofs:aA(),drips:d,glints:[{position:new _(-2,3,1),radius:2},{position:new _(lt.x,1.9,Bt.front+1),radius:2},{position:new _(l.lampHead.x-.25,2.6,l.lampHead.z+.1),radius:1.6}],windYaw:(o()-.5)*1.2,windSlant:.06+o()*.12},this.framing={points:Qx(),view:{...Bx}},this.glowA=new qe(-2,0,1,3.4),this.glowB=new qe(lt.x,0,Bt.front+.8,3),this.syncColors(),e.invalidateShadows()}context;root=new nt;framing;weather;reflectionPlaneY=Pt.ground;surfaces;puddles;focusPoint=new _(lt.x,lt.y,lt.z);rebuildsForSeed=!0;world=new nt;lights;signs;steam;lightCones;windows;glowA;glowB;setContent(e){this.signs.setContent(e)}swapSong(e,t){this.setContent(t)}direct(e){let{songTime:t,ambientTime:n,chorus:r,staticMode:s,environment:o,look:a}=e;e.targetChanged?this.signs.showBoard(e.target,e.lines,e.immediate,e.showText):e.preheat&&this.signs.preheat(e.preheat,e.lines,e.showText);let l=o.daylight,c=1-l,h=s?1:Pi(n+4.2,`${e.seed}:lamp`,.45),d=s?1:Pi(n+.6,`${e.seed}:tube`,2.2),u=a.streetLamps*(.75+.25*h),{beat:f}=e,p=a.artificial*f.warm,x=(.25+.75*c)*(.85+.15*e.flicker);this.lights.setLevels({bar:p*(1+.1*r),screen:(1-.8*l)*(1+.2*r),neon:x*f.neon,holo:1-.85*l,stall:.3+.7*a.streetLamps,lamp:u,pools:(1-.85*l)*(1+f.thump)});let g=this.context.materials;g.setGlowLevel("barBacklight",p*(1+.15*r)),g.setGlowLevel("barStrip",p),g.setGlowLevel("barWindow",p),g.setGlowLevel("pendant",p),g.setGlowLevel("jukebox",p*(.65+.6*e.audio)),g.setGlowLevel("shopGlow",p),g.setGlowLevel("cafe",p),g.setGlowLevel("stripPink",x*kn(f,1)),g.setGlowLevel("stripCyan",x*kn(f,2)),g.setGlowLevel("pharmacy",p),g.setGlowLevel("shopWarm",p),g.setGlowLevel("tube",p*d*d),g.setGlowLevel("stallBulb",.4+.6*a.streetLamps),g.setGlowLevel("lampHead",.15+.85*a.streetLamps),g.setGlowLevel("vending",p),g.setGlowLevel("holoLens",.4+.6*c),this.windows.material.color.setScalar((.28+.6*lA(l))*f.warm),this.signs.update({songTime:t,ambientTime:n,delta:e.delta,staticMode:s,chorus:r,audio:e.audio,flicker:e.flicker,artificial:a.artificial,daylight:l,beat:f}),this.steam.update(n,e.atmosphere.wind),this.lightCones.update(n,u*(1-.6*l));let m=e.atmosphere,y=1-.85*l;m.glowA.copy(this.glowA),m.glowB.copy(this.glowB),m.glowColorA.copy(this.context.blend.get("neonPink")).multiplyScalar(.42*x*f.neon*y),m.glowColorB.copy(this.context.blend.get("barLight")).multiplyScalar(.36*p*y)}syncColors(){this.context.materials.syncColors(),this.lights.sync(),this.steam.syncColors(),this.lightCones.syncColors()}get busy(){return this.signs.busy}dispose(){let e=new Set(this.context.geometryCache.values());this.world.traverse(t=>{(t instanceof Ae||t instanceof Hi||t instanceof zi)&&e.add(t.geometry)}),e.forEach(t=>t.dispose()),this.signs.dispose(),this.lights.dispose(),this.steam.dispose(),this.lightCones.dispose(),this.context.materials.dispose(),this.root.removeFromParent()}},$x={resolveArt:rA,create:i=>new kf(i)};var ev=Math.PI/180,st={road:0,lot:.02,apron:.1},Kn={z0:2.35,z1:6,curb:.16,lanes:[3.36,4.99],gaps:[[-1.2,.8],[1.8,3.6]]},it={x0:1.4,x1:5.9,z0:-5.6,z1:-1.4,under:3.85,top:4.3,columns:[[2.05,-2.1],[5.25,-2.1],[2.05,-4.9],[5.25,-4.9]]},tv={x0:2.45,x1:4.85,z:[-4.35,-2.75],width:.5,height:.16,pumps:[3.05,4.25]},Sr={x0:1.2,x1:6,z0:-6,z1:.4},on={rear:-5.85,front:1.1,z0:-5.7,z1:-3.6,deck:1,boxTop:3.4,boxFront:-.7,cabBack:-.55,cabTop:2.75},ni={x:(on.rear+on.boxFront)/2,y:(on.deck+.22+on.boxTop-.16)/2,z:on.z1+.03,width:on.boxFront-on.rear-.36,height:on.boxTop-.16-(on.deck+.22)},ii={x:[-4.75,-2.85,-.95],z:-.3,width:1.9,depth:3.6},Gf={length:3.2,width:1.42,height:1.38},Vf={x:3.65,z:-.95},Wf={x:3.1,z:1.1},nv={airPump:{x:1.6,z:-.75,width:.36,depth:.3},bins:{x:1.6,z:[-1.2,-1.57],size:.34},tires:{x:5.6,z:-2.9,radius:.37}},iv={x:5.35,z:1.75,height:4.1,width:1},il={x:-5.25,z:1.85,height:6.4},rv={x:.9,z:1.85,height:5,arm:1.2},rl={azimuth:25*ev,elevation:30*ev,zoom:1.48};var vu=class{constructor(e,t,n,r){this.blend=e;this.group.name="StationLights";let s=(c,h,d,u)=>{let f=new xr(16777215,c,h,2);return f.position.copy(d),f.name=u,f};this.canopy=[it.x0+1.3,it.x1-1.3].map((c,h)=>{let d=new $i(16777215,16,9,1.15,.7,2);return d.name=`Lights/canopy${h}`,d.position.set(c,it.under-.06,(it.z0+it.z1)/2),d.target.position.set(c,0,(it.z0+it.z1)/2+.4),d}),this.lamp=new $i(16777215,24,9,.9,.6,2),this.lamp.name="Lights/lotLamp",this.lamp.position.copy(n),this.lamp.target.position.set(n.x-.4,0,n.z-.6),this.neon=s(3,5,r,"Lights/motel"),this.screen=s(2.4,5.5,new _(ni.x,ni.y-.4,ni.z+1.4),"Lights/screen");let o=$r();this.textures.push(o);let a=(c,h,d,u,f)=>{let p=t.track(new Ct({color:16777215,map:o,transparent:!0,blending:$t,depthWrite:!1})),x=new Fe(u[0],u[1]).rotateX(-Math.PI/2),g=new Ae(x,p);return g.position.set(f[0],f[1]+.016,f[2]),g.renderOrder=1,g.name=`Pool/${d}`,this.pools.push({mesh:g,material:p,key:c,level:h,source:d}),g},l=[a("canopyLight",.34,"canopy",[it.x1-it.x0+1.2,it.z1-it.z0+1.4],[(it.x0+it.x1)/2,st.apron,(it.z0+it.z1)/2]),a("streetLight",.5,"lamp",[3.4,3.4],[n.x-.4,st.road,n.z-.6]),a("boardLit",.16,"screen",[5.2,2.6],[ni.x,st.road,ni.z+1.5])];this.group.add(...this.canopy,...this.canopy.map(c=>c.target),this.lamp,this.lamp.target,this.neon,this.screen,...l),this.sync()}blend;group=new nt;canopy;lamp;neon;screen;pools=[];textures=[];levels={canopy:1,lamp:1,neon:1,screen:1,pools:1};setLevels(e){let t=this.levels;t.canopy===e.canopy&&t.lamp===e.lamp&&t.neon===e.neon&&t.screen===e.screen&&t.pools===e.pools||(this.levels=e,this.sync())}sync(){let e=this.levels;this.canopy.forEach(t=>{t.color.copy(this.blend.get("canopyLight")),t.intensity=16*e.canopy}),this.lamp.color.copy(this.blend.get("streetLight")),this.lamp.intensity=24*e.lamp,this.neon.color.copy(this.blend.get("neon")),this.neon.intensity=3*e.neon,this.screen.color.copy(this.blend.get("boardLit")),this.screen.intensity=2.4*e.screen,this.pools.forEach(({material:t,key:n,level:r,source:s})=>{t.color.copy(this.blend.get(n)).multiplyScalar(r*e[s]*e.pools)})}dispose(){this.pools.forEach(e=>e.mesh.geometry.dispose()),this.textures.forEach(e=>e.dispose())}};var sv=[["taxi","sedan","taxi"],["sedan","taxi","taxi"],["taxi","taxi","sedan"],["taxi","empty","taxi"],["sedan","taxi","empty"],["empty","taxi","sedan"]],Xf=(i,e,t)=>{let n=Gn(`station:${i}`),r=(a,l)=>a+(l-a)*n(),s=sv[Math.floor(n()*sv.length)],o=s.map((a,l)=>a==="sedan"?l:-1).filter(a=>a>=0);return{stalls:s,carColors:s.map(()=>Math.floor(n()*e)),pumpColor:Math.floor(n()*e),keiColor:Math.floor(n()*e),taxiLivery:Math.floor(n()*t),pumpCar:n()<.7,keiTruck:n()<.6,hazardStall:o.length&&n()<.75?o[Math.floor(n()*o.length)]:-1,windYaw:r(-.6,.6),windSlant:r(.06,.2),puddleOffset:[r(-40,40),r(-40,40)],puddleAmount:r(.45,.75)}};var ov=(i,e)=>{let t=Mn(i),{width:n,height:r}=i;t.fillStyle=e.base,t.fillRect(0,0,n,r);let s=r*.86,o=r*.2,a=(r-s)/2;t.fillStyle=e.brand[0],t.beginPath(),t.arc(o+s/2,a+s/2,s/2,0,Math.PI*2),t.fill(),Mi(t,e.icon,e.fallbacks,o+s*.2,a+s*.2,s*.6,"#ffffff",2.4);let l=r*1.7,c=o+s+r*.3,h=n-l-r*.3;t.textBaseline="middle",t.textAlign="left",t.fillStyle=e.text,jt(t,e.font,e.name,h-c,r*.62),t.fillText(e.name,c,r*.53),t.fillStyle=e.brand[2],t.beginPath(),t.roundRect(n-l-r*.12,r*.16,l,r*.68,r*.12),t.fill(),t.fillStyle="#ffffff",t.textAlign="center",jt(t,{...e.font,weight:800},"SELF",l*.8,r*.46),t.fillText("SELF",n-l/2-r*.12,r*.53)},cA={0:"abcdef",1:"bc",2:"abdeg",3:"abcdg",4:"bcfg",5:"acdfg",6:"acdefg",7:"abc",8:"abcdefg",9:"abcdfg","-":"g"," ":""},hA=(i,e,t,n,r,s,o,a)=>{let l=cA[e]??"",c=r*.18,h=s/2,d=(u,f,p,x,g)=>{i.fillStyle=l.includes(u)?o:a,i.beginPath(),x?(i.moveTo(f+c*.5,p),i.lineTo(f+c,p-c*.5),i.lineTo(f+g-c,p-c*.5),i.lineTo(f+g-c*.5,p),i.lineTo(f+g-c,p+c*.5),i.lineTo(f+c,p+c*.5)):(i.moveTo(f,p+c*.5),i.lineTo(f+c*.5,p+c),i.lineTo(f+c*.5,p+g-c),i.lineTo(f,p+g-c*.5),i.lineTo(f-c*.5,p+g-c),i.lineTo(f-c*.5,p+c)),i.closePath(),i.fill()};d("a",t,n+c*.5,!0,r),d("g",t,n+h,!0,r),d("d",t,n+s-c*.5,!0,r),d("f",t+c*.5,n,!1,h),d("e",t+c*.5,n+h,!1,h),d("b",t+r-c*.5,n,!1,h),d("c",t+r-c*.5,n+h,!1,h)},av=(i,e)=>{let t=Mn(i),{width:n,height:r}=i;t.fillStyle="#f4f2ec",t.fillRect(0,0,n,r);let s=r*.34;t.fillStyle=e.brand[0],t.fillRect(0,0,n,s),t.fillStyle=e.brand[2],t.fillRect(0,s-r*.025,n,r*.025);let o=s*.62;Mi(t,e.icon,e.fallbacks,(n-o)/2,s*.08,o,"#ffffff",2.3),t.fillStyle="#ffffff",t.textAlign="center",t.textBaseline="middle",jt(t,{...e.font,weight:800},"SELF",n*.8,s*.2),t.fillText("SELF",n/2,s*.84);let a=s+r*.03,l=(r-a-r*.03)/e.rows.length,c=g=>g.split("").reduce((m,y,S)=>m+(y===":"?.26:.52)+(S>0&&y!==":"&&g[S-1]!==":"?.1664:0),0),h=Math.max(...e.rows.map(g=>c(g.value)),1),d=l*.06,u=l*.88,f=u*.28,p=u-f-u*.06,x=Math.min(p*.88,n*.8/h);e.rows.forEach((g,m)=>{let y=a+m*l;t.fillStyle="#16191f",t.fillRect(n*.05,y+d,n*.9,u),t.fillStyle="#e8eaee",t.textAlign="left",jt(t,e.font,g.label,n*.78,f*.62),t.fillText(g.label,n*.1,y+d+f*.58);let S=g.value.split(""),v=x*.52,A=v*.32,T=v*.5,R=n*.9-c(g.value)*x,b=y+d+f+(p-x)/2;S.forEach((w,P)=>{if(P>0&&w!==":"&&S[P-1]!==":"&&(R+=A),w===":"){t.fillStyle=e.digit;let L=v*.09;t.beginPath(),t.arc(R+T*.5,b+x*.32,L,0,Math.PI*2),t.arc(R+T*.5,b+x*.72,L,0,Math.PI*2),t.fill(),R+=T;return}hA(t,w,R,b,v,x,e.digit,"rgba(255,255,255,0.05)"),R+=v})})},lv=(i,e,t)=>{let n=Mn(i),{width:r,height:s}=i;n.fillStyle="#10161c",n.fillRect(0,0,r,s),n.textAlign="center",n.textBaseline="middle";let o="MOTEL".split(""),a=s/(o.length+.2);n.font=hn({...e,weight:800},Math.min(r*.72,a*.86)),o.forEach((l,c)=>Is(n,l,r/2,a*(c+.6),t,r*.08))},cv=(i,e,t,n)=>{let r=Mn(i),{width:s,height:o}=i;r.fillStyle="#10161c",r.fillRect(0,0,s,o),r.textAlign="center",r.textBaseline="middle",jt(r,e,t,s*.86,o*.62),Is(r,t,s/2,o*.54,n,o*.1)},Yf=(i,e,t)=>{let n=Mn(i),{width:r,height:s}=i;n.fillStyle="#10161c",n.fillRect(0,0,r,s),n.textBaseline="middle",n.font=hn({...e,weight:800},s*.62),n.textAlign="left",t?Is(n,"NO",r*.05,s*.55,"#ff3b4a",s*.12):(n.fillStyle="#3a2328",n.fillText("NO",r*.05,s*.55)),n.textAlign="right",Is(n,"VACANCY",r*.95,s*.55,"#58f0a0",s*.12)};var uA=`
attribute float aIndex;
uniform float uTime;
uniform float uCount;
varying float vOn;
void main() {
    // \u8D70\u9A6C\u706F\uFF1A\u6BCF\u56DB\u4E2A\u706F\u6CE1\u4E00\u7EC4\uFF0C\u4EAE\u7684\u90A3\u4E00\u4F4D\u6CBF\u7740\u7BAD\u5934\u5F80\u524D\u8D70\u3002
    float phase = fract((aIndex - uTime * 6.0) / 4.0);
    vOn = step(0.5, phase);
    gl_Position = projectionMatrix * viewMatrix * modelMatrix * instanceMatrix * vec4(position, 1.0);
}
`,dA=`
uniform vec3 uColor;
uniform float uLevel;
varying float vOn;
void main() {
    gl_FragColor = vec4(uColor * mix(0.18, 1.9, vOn) * uLevel, 1.0);
    #include <tonemapping_fragment>
    #include <colorspace_fragment>
}
`,hv=(i,e=4)=>{let t=new Qt(i);return t.colorSpace=Gt,t.anisotropy=e,t},sl=(i,e,t)=>{let n=new Ae(new Fe(e.width,e.height),i);return n.name=t,n.position.copy(e.position),n.rotation.y=e.rotationY,n},uv=i=>{let e=Math.max(0,Math.floor(i)),t=Math.min(99,Math.floor(e/60));return`${String(t).padStart(2," ")}:${String(e%60).padStart(2,"0")}`},yu=class{constructor(e,t,n){this.blend=t;this.group.name="Signs",this.screen=new is(e,t,n.screen.width,n.screen.height),this.group.add(this.screen.createFace(n.screen.position,n.screen.rotationY,"Truck/screen")),this.tickers=n.andons.map((p,x)=>{let g=new ns(e,t,p.width,p.height,10);return this.group.add(g.createFace(p.position,p.rotationY,`Taxi${x}/andon`)),{strip:g,role:p.role}}),this.canopy=this.staticSign(e,1024,Math.round(1024*n.canopy[0].height/n.canopy[0].width),.82),n.canopy.forEach((p,x)=>this.group.add(sl(this.canopy.material,p,`Canopy/sign${x}`)));let r=n.pylon[0];this.pylon=this.staticSign(e,360,Math.round(360*r.height/r.width),.92),n.pylon.forEach((p,x)=>this.group.add(sl(this.pylon.material,p,`Pylon/face${x}`)));let{tall:s,name:o,vacancy:a}=n.motel;this.motelTall=this.staticSign(e,256,Math.round(256*s.height/s.width),1.15),this.group.add(sl(this.motelTall.material,s,"Motel/tall")),this.motelName=this.staticSign(e,640,Math.round(640*o.height/o.width),1.1),this.group.add(sl(this.motelName.material,o,"Motel/name")),this.vacancy=this.staticSign(e,384,Math.round(384*a.height/a.width),1.1),this.group.add(sl(this.vacancy.material,a,"Motel/vacancy"));let l=$n(this.vacancy.canvas.width,this.vacancy.canvas.height);this.vacancyFull={canvas:l,texture:hv(l)};let c=new gi(.04,8,6);this.geometries.push(c);let h=n.motel.bulbs,d=new Float32Array(h.length).map((p,x)=>x);c.setAttribute("aIndex",new Zn(d,1)),this.bulbMaterial=e.track(new at({vertexShader:uA,fragmentShader:dA,uniforms:{uTime:{value:0},uCount:{value:h.length},uColor:{value:new re(1,.82,.48)},uLevel:{value:1}}}));let u=new rn(c,this.bulbMaterial,h.length);u.name="Motel/bulbs";let f=new Ve;h.forEach((p,x)=>{f.makeTranslation(p.x,p.y,p.z),u.setMatrixAt(x,f)}),u.castShadow=!1,this.group.add(u)}blend;group=new nt;screen;tickers;statics=[];canopy;pylon;motelTall;motelName;vacancy;vacancyFull;bulbMaterial;geometries=[];content=null;boardTarget=null;lines=[];pylonKey="";full=!1;staticSign(e,t,n,r){let s=$n(t,n),o=hv(s),a=e.track(new Ct({map:o}));a.color.setScalar(r);let l={canvas:s,texture:o,material:a,level:r};return this.statics.push(l),l}get font(){return this.content.font}setContent(e){this.content=e;let{palette:t,font:n,song:r,fallbacks:s}=e,o=l=>e.icons.length?e.icons[l%e.icons.length]:s[l%s.length],a=r.title||r.album||"MACHI";ov(this.canopy.canvas,{font:n,name:(r.artist||r.album||a).toUpperCase(),icon:o(0),fallbacks:s,base:t.signBase,text:t.signText,brand:t.brand}),lv(this.motelTall.canvas,n,t.neon),cv(this.motelName.canvas,n,a,t.brand[2]),Yf(this.vacancy.canvas,n,!1),Yf(this.vacancyFull.canvas,n,!0),this.vacancyFull.texture.needsUpdate=!0,this.statics.forEach(l=>{l.texture.needsUpdate=!0}),this.pylonKey="",this.screen.setContent({palette:t,font:n,measure:Io(n),matchers:Oo(e.theme.wordColors),cardTitle:`\u266A ${r.title||"MACHI"}`,cardSubtitle:r.artist||r.album||""}),this.tickers.forEach(l=>l.strip.invalidate())}showBoard(e,t,n,r=!0){this.lines=t,this.boardTarget=e,this.screen.show(e,t,n,r),this.tickers.forEach(s=>{s.role==="ticker"&&s.strip.invalidate()})}preheat(e,t,n){this.screen.preheat(e,t,n)}paintPylon(e,t){let n=this.content,r=n.song.lines,s=r.length?r[r.length-1].endTime:0,o=[{label:"\u30EC\u30AE\u30E5\u30E9\u30FC",value:uv(e)},{label:"\u30CF\u30A4\u30AA\u30AF",value:uv(s)},{label:"\u8EFD\u6CB9",value:t>=0?String(t+1).padStart(3," "):"---"}],a=o.map(c=>c.value).join("|");if(a===this.pylonKey)return;this.pylonKey=a;let l=n.icons;av(this.pylon.canvas,{font:this.font,icon:l.length?l[0]:n.fallbacks[0],fallbacks:n.fallbacks,brand:n.palette.brand,rows:o,digit:"#ff5a3c"}),this.pylon.texture.needsUpdate=!0}update(e){let t=this.content;if(!t)return;this.screen.update(e);let n=this.screen.chorus;this.tickers.forEach(a=>{if(!a.strip.hasText&&this.boardTarget){let l=a.role==="ticker"?Ph(this.boardTarget,this.lines,t.song,"MACHI"):`\u266A ${t.song.title||"MACHI"}${t.song.artist?` \u2014 ${t.song.artist}`:""}   \u25C6   \u7A7A\u8ECA   \u25C6   `;a.strip.setText(l,t.font)}a.strip.update({delta:e.delta,staticMode:e.staticMode,speed:.8+.4*n,audio:e.audio})}),this.paintPylon(e.songTime,e.lineIndex);let r=n>.5;r!==this.full&&(this.full=r,this.vacancy.material.map=r?this.vacancyFull.texture:this.vacancy.texture,this.vacancy.material.needsUpdate=!0);let{beat:s}=e,o=(.8+.2*e.flicker)*(1+.15*n)*kn(s,0);this.motelTall.material.color.setScalar(this.motelTall.level*o*e.artificial),this.motelName.material.color.setScalar(this.motelName.level*e.artificial*kn(s,1)),this.vacancy.material.color.setScalar(this.vacancy.level*e.artificial*kn(s,2)),this.canopy.material.color.setScalar(this.canopy.level*(.7+.3*e.artificial)*bo(s,1)),this.pylon.material.color.setScalar(this.pylon.level*(.75+.25*e.artificial)*bo(s,2)),this.bulbMaterial.uniforms.uTime.value=e.staticMode?0:e.ambientTime,this.bulbMaterial.uniforms.uLevel.value=e.artificial,this.bulbMaterial.uniforms.uColor.value.copy(this.blend.get("streetLight"))}get busy(){return this.screen.busy}dispose(){this.screen.dispose(),this.tickers.forEach(e=>e.strip.dispose()),this.statics.forEach(e=>e.texture.dispose()),this.vacancyFull.texture.dispose(),this.geometries.forEach(e=>e.dispose()),this.group.traverse(e=>{e instanceof Ae&&e.name.match(/^(Canopy|Pylon|Motel)\//)&&e.geometry.dispose()})}};var an=(i,e,t)=>new _(i,e,t),dv=i=>{let e=Bn.half,t=Yi(i.toon("asphalt"),-e,e,-e,e,st.road,"Surface/road"),n=Yi(i.toon("concrete"),Sr.x0,Sr.x1,Sr.z0,Sr.z1,st.apron,"Surface/apron"),r=Pe("Base/Surfaces",t,n);r.userData.dynamic=!0;let s=i.toon("concrete"),o=i.toon("curb"),a=[];a.push(B(s,Sr.x0+.002,Sr.x1-.002,st.road,st.apron-.004,Sr.z0+.002,Sr.z1-.002,{radius:.02,name:"Apron/slab"}));let l=Kn.z0-Kn.curb,c=-e;[...Kn.gaps,[e,e]].forEach(([y,S])=>{y-c>.05&&a.push(B(o,c,y,st.road,.12,l,Kn.z0,{radius:.02,name:"Curb"})),c=S});let h=[],d=(Kn.lanes[0]+Kn.lanes[1])/2;for(let y=-e+.3;y<e-.6;y+=1.4)h.push({x:y+.4,z:d,w:.8,d:.1});h.push({x:0,z:Kn.z0+.22,w:e*2,d:.08}),h.push({x:0,z:Kn.z1-.2,w:e*2,d:.08});let u=[ii.x[0]-ii.width/2,...ii.x.map(y=>y+ii.width/2)];u.forEach(y=>h.push({x:y,z:ii.z,w:.09,d:ii.depth})),h.push({x:(u[0]+u[u.length-1])/2,z:ii.z-ii.depth/2,w:u[u.length-1]-u[0]+.09,d:.09});let f=new Fe(1,1).rotateX(-Math.PI/2),p=new rn(f,i.toon("roadPaint"),h.length);p.name="Base/Paint",p.receiveShadow=!0;let x=new Ve;h.forEach((y,S)=>{x.makeScale(y.w,1,y.d),x.setPosition(y.x,st.road+.006,y.z),p.setMatrixAt(S,x)}),a.push(p),ii.x.forEach(y=>{a.push(Me(i.toon("curb"),[.9,.1,.16],[y,st.road,ii.z-ii.depth/2+.45],{radius:.03,name:"WheelStop"}))});let g=Le(new wt(.34,.34,.02,24),i.toon("darkMetal"),{name:"Manhole",castShadow:!1});return g.position.set(-2.6,st.road+.01,d+.4),a.push(g),{group:Pe("Base",No(i),Pe("Base/Lot",...a),r),roadSurface:t,lotSurfaces:[n]}},fv=i=>{let e=it,t=[];t.push(B(i.toon("canopyUnder"),e.x0,e.x1,e.under,e.top-.06,e.z0,e.z1,{radius:.04,name:"Canopy/deck"})),t.push(B(i.toon("canopyTop"),e.x0-.04,e.x1+.04,e.top-.08,e.top,e.z0-.04,e.z1+.04,{radius:.03,name:"Canopy/lid"}));let n=(a,l,c,h)=>{let d=i.toon(a),u=.02+h;t.push(B(d,e.x0-u,e.x1+u,l,c,e.z1-.02,e.z1+u,{radius:.01,name:`Canopy/band:${a}`})),t.push(B(d,e.x0-u,e.x1+u,l,c,e.z0-u,e.z0+.02,{radius:.01,name:`Canopy/band:${a}`})),t.push(B(d,e.x1-.02,e.x1+u,l,c,e.z0-u,e.z1+u,{radius:.01,name:`Canopy/band:${a}`})),t.push(B(d,e.x0-u,e.x0+.02,l,c,e.z0-u,e.z1+u,{radius:.01,name:`Canopy/band:${a}`}))};n("brand0",e.under-.02,e.under+.14,.01),n("brand2",e.under+.16,e.under+.21,.012),e.columns.forEach(([a,l],c)=>{t.push(Me(i.toon("canopyColumn"),[.32,e.under-st.apron,.32],[a,st.apron,l],{radius:.03,name:`Canopy/column${c}`})),t.push(Me(i.toon("brand0"),[.34,.5,.34],[a,1.4,l],{radius:.03,name:"Canopy/columnBand"})),t.push(Me(i.toon("caution"),[.5,.42,.5],[a,st.apron,l],{radius:.05,name:"Canopy/guard"}))});let r=[];for(let a=0;a<2;a+=1)for(let l=0;l<3;l+=1){let c=e.x0+.85+l*((e.x1-e.x0-1.7)/2),h=e.z0+1.2+a*(e.z1-e.z0-2.4),d=Le(new Fe(.9,.5).rotateX(Math.PI/2),i.glow("canopyLight"),{name:"Canopy/light",castShadow:!1,receiveShadow:!1});d.position.set(c,e.under-.005,h),t.push(d),r.push(an(c,e.under-.05,h))}let s={position:an((e.x0+e.x1)/2,e.top-.2,e.z1+.035),rotationY:0,width:2.3,height:.34},o={position:an(e.x1+.035,e.top-.2,(e.z0+e.z1)/2),rotationY:Math.PI/2,width:2.3,height:.34};return{group:Pe("Canopy",...t),lights:r,signFront:s,signRight:o}},pv=i=>{let e=tv,t=[],n=i.toon("darkMetal");return e.z.forEach((r,s)=>{t.push(B(i.toon("concrete"),e.x0,e.x1,st.apron,st.apron+e.height,r-e.width/2,r+e.width/2,{radius:.05,name:"Island"})),[e.x0+.12,e.x1-.12].forEach(o=>{t.push(pt(i.toon("caution"),.06,.75,[o,st.apron+e.height,r],{segments:10,name:"Island/bollard"}))}),e.pumps.forEach((o,a)=>{let l=st.apron+e.height;t.push(Me(i.toon("pumpBody"),[.55,1.45,.36],[o,l,r],{radius:.05,name:`Pump${s}${a}`})),t.push(Me(i.toon("brand0"),[.58,.24,.39],[o,l+1.45,r],{radius:.04,name:"Pump/crown"})),[-1,1].forEach(c=>{let h=Le(new Fe(.34,.2),i.glow("pumpScreen"),{name:"Pump/screen",castShadow:!1,receiveShadow:!1});h.position.set(o,l+1.05,r+c*.185),c<0&&(h.rotation.y=Math.PI),t.push(h);let d=an(o+c*.3,l+.8,r);t.push(Me(n,[.08,.2,.12],[d.x,d.y-.1,d.z],{radius:.02,name:"Pump/nozzle"}));let u=an(o+c*.2,l+1.3,r),f=an(o+c*.42,l+.35,r+.05);t.push(At(n,u,f,.025,{name:"Pump/hose",castShadow:!1})),t.push(At(n,f,d,.025,{name:"Pump/hose",castShadow:!1}))})})}),Pe("Islands",...t)},mv=i=>{let e=iv,t=rl.azimuth*.6,n=new nt;n.name="Pylon";let r=.9,s=e.height-r;n.add(Me(i.toon("darkMetal"),[.1,r+.1,.14],[-e.width*.3,st.road,0],{radius:.02,name:"Post"}),Me(i.toon("darkMetal"),[.1,r+.1,.14],[e.width*.3,st.road,0],{radius:.02,name:"Post"}),Me(i.toon("canopyFascia"),[e.width,s,.22],[0,r,0],{radius:.05,name:"Box"}),Me(i.toon("brand0"),[e.width+.04,.08,.26],[0,e.height-.02,0],{radius:.02,name:"Cap"}),Me(i.toon("concrete"),[e.width+.2,.16,.5],[0,st.road,0],{radius:.03,name:"Footing"})),n.position.set(e.x,0,e.z),n.rotation.y=t;let o=e.width-.08,a=s-.1,l=an(0,r+s/2,0),c=[1,-1].map(h=>({position:l.clone().setZ(h*.115).applyAxisAngle(new _(0,1,0),t).add(an(e.x,0,e.z)),rotationY:t+(h>0?0:Math.PI),width:o,height:a}));return{group:n,faces:c}},gv=i=>{let e=il,t=new nt;t.name="MotelSign";let n=i.toon("motelBack"),r=i.glow("motelNeon");t.add(pt(i.toon("motelPole"),.11,e.height,[0,st.road,0],{radiusTop:.09,segments:12,name:"Pole"})),t.add(pt(i.toon("concrete"),.3,.2,[0,st.road,0],{segments:14,name:"Footing"}));let s={w:.86,h:2.5,y0:e.height-2.55,x:.38};t.add(Me(n,[s.w,s.h,.26],[s.x,s.y0,0],{radius:.06,name:"Tall"})),t.add(Me(r,[s.w+.06,.04,.3],[s.x,s.y0+s.h,0],{radius:.01,name:"Tall/trim",castShadow:!1})),t.add(Me(r,[s.w+.06,.04,.3],[s.x,s.y0-.04,0],{radius:.01,name:"Tall/trim",castShadow:!1}));let o={w:2.1,h:.62,y0:s.y0-.85,x:.55};t.add(Me(n,[o.w,o.h,.26],[o.x,o.y0,0],{radius:.05,name:"Name"}));let a={w:1.3,h:.34,y0:o.y0-.5,x:.7};t.add(Me(n,[a.w,a.h,.24],[a.x,a.y0,0],{radius:.04,name:"Vacancy"}));let l=new mi,c=s.x+s.w/2,h=s.y0+s.h*.78,d=o.y0+o.h+.28;l.moveTo(c,h),l.lineTo(c+.85,h),l.lineTo(c+.85,d),l.lineTo(c+1.12,d),l.lineTo(c+.65,o.y0+o.h+.02),l.lineTo(c+.18,d),l.lineTo(c+.45,d),l.lineTo(c+.45,h-.4),l.lineTo(c,h-.4),l.closePath();let u=new mr(l,{depth:.12,bevelEnabled:!1});u.translate(0,0,-.06),t.add(Le(u,i.toon("brand0"),{name:"Arrow"}));let f=rl.azimuth;t.position.set(e.x,0,e.z),t.rotation.y=f,t.updateMatrixWorld(!0);let p=(y,S,v)=>an(y,S,v).applyMatrix4(t.matrixWorld),x=(y,S,v,A,T)=>({position:p(y,S,T),rotationY:f,width:v,height:A}),g=l.getPoints(1),m=[];for(let y=0;y<g.length-1;y+=1){let S=g[y],v=g[y+1],A=Math.max(1,Math.round(S.distanceTo(v)/.16));for(let T=0;T<A;T+=1){let R=S.clone().lerp(v,T/A);m.push(p(R.x,R.y,.075))}}return{group:t,tall:x(s.x,s.y0+s.h/2,s.w-.12,s.h-.12,.135),name:x(o.x,o.y0+o.h/2,o.w-.1,o.h-.1,.135),vacancy:x(a.x,a.y0+a.h/2,a.w-.08,a.h-.06,.125),bulbs:m,rotationY:f,glow:p(.8,s.y0+.5,.6)}},xv=i=>{let e=rv,t=i.toon("pole"),n=st.road+e.height,r=[pt(t,.085,e.height,[e.x,st.road,e.z],{radiusTop:.06,segments:10,name:"Pole"}),pt(i.toon("darkMetal"),.13,.3,[e.x,st.road,e.z],{segments:10,name:"Foot"}),At(t,an(e.x,n-.15,e.z),an(e.x-e.arm,n+.05,e.z-.4),.04,{name:"Arm"}),Me(i.toon("darkMetal"),[.6,.1,.3],[e.x-e.arm-.1,n-.04,e.z-.45],{radius:.04,name:"Head",rotationY:.3})],s=Le(new Fe(.5,.22).rotateX(Math.PI/2),i.glow("lampHead"),{name:"Lens",castShadow:!1,receiveShadow:!1});return s.position.set(e.x-e.arm-.1,n-.045,e.z-.45),s.rotation.y=.3,r.push(s),{group:Pe("LotLamp",...r),head:an(e.x-e.arm-.1,n-.06,e.z-.45)}},vv=i=>{let e=[],t=i.toon("darkMetal"),{airPump:n,bins:r,tires:s}=nv;e.push(Me(i.toon("brand2"),[n.width,1.1,n.depth],[n.x,st.apron,n.z],{radius:.04,name:"AirPump"})),e.push(At(t,an(n.x+.1,st.apron+.95,n.z+.15),an(n.x+.3,st.apron+.1,n.z+.3),.02,{name:"AirPump/hose",castShadow:!1}));let o=new gr(.26,.11,8,18).rotateX(Math.PI/2);for(let a=0;a<4;a+=1){let l=Le(o,i.toon("rubber"),{name:"Tire"});l.position.set(s.x,st.apron+.11+a*.21,s.z),e.push(l)}r.z.forEach((a,l)=>{e.push(Me(i.toon(l===0?"brand0":"brand2"),[r.size,.78,r.size],[r.x,st.apron,a],{radius:.03,name:"Bin"}))}),e.push(Me(i.toon("canopyColumn"),[.9,1,.32],[5.3,st.apron,-5.55],{radius:.03,name:"OilRack"}));for(let a=0;a<6;a+=1)e.push(Me(i.toon(`product${a}`),[.1,.18,.08],[4.95+a%3*.32,st.apron+1+Math.floor(a/3)*0,-5.42],{radius:.01,name:"OilCan"}));return Pe("StationProps",...e)},yv=()=>{let i=Bn.half,e=[];return[-i,i].forEach(t=>[-i,i].forEach(n=>{e.push(an(t,0,n)),(n<0||t<0)&&e.push(an(t,-Bn.depth,n))})),e.push(an(it.x0,it.top,it.z0),an(it.x1,it.top,it.z0),an(it.x1,it.top,it.z1)),e.push(an(il.x,il.height+.2,il.z)),e.push(an(-5.9,3.5,-5.7),an(1.1,3.5,-5.7)),e};var fA=.27,bv=(i,e,t,n=fA,r=.2)=>{let s=new wt(n,n,r,14);s.rotateZ(Math.PI/2);let o=Le(s,i.toon("rubber"),{name:"Wheel"});return o.position.set(e,n,t),o},bu=(i,e,t,n,r,s=!1)=>{let o=s?"hazard":"hazardIdle",a=e==="kei"?3:Gf.length,l=e==="kei"?1.36:Gf.width,c=a/2,h=i.toon(t),d=i.toon("carGlass"),u=i.toon("darkMetal"),f=[],p;if(e==="kei"){f.push(B(h,-l/2,l/2,.3,.72,-c,c,{radius:.06,name:"Kei/chassis"})),f.push(B(h,-l/2+.02,l/2-.02,.72,1.42,c-1.05,c,{radius:.1,name:"Kei/cab"})),f.push(B(d,-l/2+.06,l/2-.06,.95,1.36,c-.06,c+.005,{radius:.03,name:"Kei/windshield"})),f.push(B(d,-l/2-.005,l/2+.005,.98,1.34,c-.95,c-.2,{radius:.02,name:"Kei/sideWindow"}));let m=-c+.04,y=c-1.12;[-1,1].forEach(S=>{f.push(B(h,S*l/2-.03,S*l/2+.03,.72,1,m,y,{radius:.01,name:"Kei/sideGate"}))}),f.push(B(h,-l/2,l/2,.72,1,m-.03,m+.03,{radius:.01,name:"Kei/tailGate"})),f.push(B(u,-l/2+.06,l/2-.06,1.42,1.48,y-.02,y+.04,{radius:.01,name:"Kei/guard"}))}else if(f.push(B(h,-l/2,l/2,.25,.8,-c,c,{radius:.14,name:"Car/body"})),f.push(B(d,-l/2+.07,l/2-.07,.78,1.3,-c*.62,c*.42,{radius:.12,name:"Car/cabin"})),f.push(B(h,-l/2+.08,l/2-.08,1.27,1.35,-c*.55,c*.32,{radius:.04,name:"Car/roof"})),f.push(B(u,-l/2-.004,l/2+.004,.52,.54,-c+.3,c-.3,{radius:.005,name:"Car/beltline"})),e==="taxi"){f.push(B(u,-.5,.5,1.35,1.35+.05,-.2,.12,{radius:.01,name:"Taxi/andonBase"})),f.push(B(i.toon("taxiTrim"),-.6,.6,1.35+.05,1.35+.43,-.18,.1,{radius:.04,name:"Taxi/andon"})),p={position:new _(0,1.35+.24,.106),width:1.08,height:.32};let y=Le(new Fe(.34,.11),i.glow("vacant"),{name:"Taxi/vacant",castShadow:!1,receiveShadow:!1});y.position.set(l/2-.42,.9,c*.42+.004),f.push(y),[-1,1].forEach(S=>{f.push(B(i.toon("taxiTrim"),S*(l/2+.004)-.004,S*(l/2+.004)+.004,.56,.66,-c+.25,c-.25,{radius:.003,name:"Taxi/stripe"}))})}f.push(B(u,-l/2+.04,l/2-.04,.22,.38,c-.04,c+.04,{radius:.03,name:"Bumper/front"})),f.push(B(u,-l/2+.04,l/2-.04,.22,.38,-c-.04,-c+.04,{radius:.03,name:"Bumper/rear"})),[-1,1].forEach(m=>{let y=Me(i.glow("carHead"),[.3,.1,.04],[m*(l/2-.26),.58,c+.005],{radius:.02,name:"Headlight",castShadow:!1}),S=Me(i.glow("carTail"),[.26,.1,.04],[m*(l/2-.22),.62,-c-.005],{radius:.02,name:"Taillight",castShadow:!1}),v=Me(i.glow(o),[.1,.06,.03],[m*(l/2-.06),.5,c+.012],{radius:.01,name:"Hazard",castShadow:!1}),A=Me(i.glow(o),[.1,.06,.03],[m*(l/2-.06),.5,-c-.012],{radius:.01,name:"Hazard",castShadow:!1});f.push(y,S,v,A),e!=="kei"&&f.push(Me(h,[.14,.08,.06],[m*(l/2+.05),.92,c*.36],{radius:.02,name:"Mirror"}))});let x=c-(e==="kei"?.5:.62);[[-1,x],[1,x],[-1,-x],[1,-x]].forEach(([m,y])=>f.push(bv(i,m*(l/2-.085),y)));let g=Le(new Fe(l+.5,a+.5).rotateX(-Math.PI/2),r,{name:"Shadow",castShadow:!1,receiveShadow:!1});return g.position.y=.004,f.push(g),{group:Pe(n,...f),andon:p}},Mv=(i,e)=>{let t=on,n=(t.z0+t.z1)/2,r=t.z1-t.z0,s=i.toon("darkMetal"),o=i.toon("truckBox"),a=i.toon("truckCab"),l=i.toon("carGlass"),c=[];c.push(B(s,t.rear+.1,t.front-.2,.55,t.deck,n-.7,n+.7,{radius:.04,name:"Truck/frame"})),c.push(B(o,t.rear,t.boxFront,t.deck,t.boxTop,t.z0,t.z1,{radius:.07,name:"Truck/box"})),c.push(B(s,t.rear+.12,t.boxFront-.12,t.deck+.14,t.boxTop-.08,t.z1-.02,t.z1+.02,{radius:.02,name:"Truck/bezel"}));let h=(t.boxFront-t.rear-.4)/7;for(let p=0;p<=7;p+=1){let x=t.rear+.2+p*h;c.push(Me(i.glow("marker"),[.1,.05,.03],[x,t.boxTop-.05,t.z1+.02],{radius:.01,name:"Marker",castShadow:!1})),c.push(Me(i.glow("marker"),[.1,.05,.03],[x,t.deck+.02,t.z1+.02],{radius:.01,name:"Marker",castShadow:!1}))}c.push(B(a,t.cabBack,t.front,.75,t.cabTop,t.z0+.05,t.z1-.05,{radius:.12,name:"Truck/cab"})),c.push(B(l,t.front-.03,t.front+.005,1.55,t.cabTop-.25,t.z0+.18,t.z1-.18,{radius:.03,name:"Truck/windshield"})),[t.z0+.045,t.z1-.045].forEach(p=>{c.push(B(l,t.front-.75,t.front-.12,1.6,t.cabTop-.3,p-.01,p+.01,{radius:.02,name:"Truck/sideWindow"}))}),c.push(B(s,t.front-.05,t.front+.06,t.cabTop-.2,t.cabTop-.12,t.z0+.1,t.z1-.1,{radius:.02,name:"Truck/visor"})),c.push(B(s,t.front-.1,t.front+.08,.45,.85,t.z0+.04,t.z1-.04,{radius:.04,name:"Truck/bumper"})),[t.z0+.32,t.z1-.32].forEach(p=>{c.push(Me(i.glow("carHead"),[.04,.14,.3],[t.front+.085,.86,p],{radius:.02,name:"Truck/headlight",castShadow:!1}))}),c.push(B(s,t.front-.03,t.front+.01,.95,1.45,(t.z0+t.z1)/2-.45,(t.z0+t.z1)/2+.45,{radius:.02,name:"Truck/grille"})),[t.z0-.08,t.z1+.08].forEach(p=>{c.push(At(s,new _(t.front-.2,2.05,p>n?t.z1-.05:t.z0+.05),new _(t.front-.05,2.05,p),.02,{name:"Truck/mirrorArm"})),c.push(Me(s,[.06,.38,.14],[t.front-.03,1.86,p],{radius:.02,name:"Truck/mirror"}))});let d=new _(t.cabBack-.1,t.cabTop+.35,t.z1-.18);c.push(pt(i.toon("metal"),.07,d.y-1,[d.x,1,d.z],{segments:10,name:"Truck/stack"})),c.push(pt(i.toon("metal"),.22,.9,[t.cabBack+.55,.12,t.z1-.3],{segments:14,name:"Truck/tank"}).rotateZ(Math.PI/2));let u=r/2-.22;[t.rear+.95,t.rear+1.95,t.front-.9].forEach(p=>{[-1,1].forEach(x=>c.push(bv(i,p,n+x*u,.45,.32)))});let f=Le(new Fe(t.front-t.rear+.6,r+.6).rotateX(-Math.PI/2),e,{name:"Truck/shadow",castShadow:!1,receiveShadow:!1});return f.position.set((t.front+t.rear)/2,.004,n),c.push(f),c.filter(p=>p.name==="Wheel").forEach(p=>p.rotateY(Math.PI/2)),{group:Pe("Truck",...c),exhaust:d.clone().setY(d.y+.05)}};var rs=["#e8eaee","#aeb5bf","#25292f","#22385f","#b8322e","#2f5a48","#d8cdb4"],Kf=[["#f1c232","#2b2f36"],["#2a2d33","#e8a23a"],["#e9ecef","#2f8a4f"],["#2f6fb0","#f1f1ec"]],pA={canopyFascia:"#f3f1eb",canopyTop:"#aeb4bc",canopyUnder:"#d4d7dd",canopyColumn:"#e5e3dd",canopyLight:"#eef4ff",pumpBody:"#ecebe6",truckBox:"#e9ecef",carGlass:"#1b2230",motelBack:"#1b333d",motelPole:"#bdb6a8",marker:"#ffae42"},mA=(i,e,t)=>{let n=Xf(e,rs.length,Kf.length),r=Kf[n.taxiLivery];return{...pA,truckCab:Wn(t.brand[2],.5,.38,.5),taxiBody:r[0],taxiTrim:r[1],car0:rs[n.carColors[0]],car1:rs[n.carColors[1]],car2:rs[n.carColors[2]],carPump:rs[n.pumpColor],carKei:rs[(n.keiColor+Ps(e,"kei",2))%rs.length]}},gA={canopyLight:{key:"canopyLight",level:2.4},pumpScreen:{key:"led",level:1.1},marker:{key:"marker",level:1.8},carHead:{key:"streetLight",level:2.2},carTail:{key:"stopRed",level:1.6},hazard:{key:"marker",level:2.4},hazardIdle:{key:"marker",level:.12},vacant:{key:"stopRed",level:1.8},lampHead:{key:"streetLight",level:3.2},motelNeon:{key:"neon",level:1.6}},ol=8,Sv=[{from:[-ol,Kn.lanes[0]],to:[ol,Kn.lanes[0]]},{from:[ol,Kn.lanes[1]],to:[-ol,Kn.lanes[1]]}],xA=(i,e)=>{let n=Math.floor(i/18),r=yi(`hazard:${e}`);if(bi(r,n,33)>.5)return!1;let s=i-n*18-bi(r,n,66)*10;return s<0||s>6?!1:Math.floor(s*2.8)%2===0},vA=()=>{let i=[];for(let e=it.x0+.2;e<it.x1;e+=.45)i.push({x:e+(Math.random()-.5)*.1,z:it.z1+.06,from:it.under-.02,to:st.apron,period:1+Math.random()*1.6,phase:Math.random()});for(let e=it.z1;e>it.z0+.3;e-=.5)i.push({x:it.x1+.06,z:e+(Math.random()-.5)*.1,from:it.under-.02,to:st.apron,period:1+Math.random()*1.6,phase:Math.random()});return i},qf=class{constructor(e){this.context=e;let{materials:t,blend:n,geometryCache:r}=e,s=Xf(e.song.seed,rs.length,Kf.length);this.variation=s,t.defineGlows(gA),this.root.name="Station";let o=$r();this.textures.push(o);let a=t.track(new Ct({color:0,alphaMap:o,transparent:!0,opacity:.5,depthWrite:!1})),l=yr(r,()=>{let m=dv(t),y=fv(t),S=mv(t),v=gv(t),A=xv(t),T=Mv(t,a),R=[],b=[];if(s.stalls.forEach((w,P)=>{if(w==="empty")return;let L=bu(t,w,w==="taxi"?"taxiBody":`car${P}`,`Stall${P}`,a,P===s.hazardStall);L.group.position.set(ii.x[P],st.road,ii.z+.15),b.push(L.group),L.andon&&R.push({position:L.andon.position.clone().add(L.group.position),rotationY:0,width:L.andon.width,height:L.andon.height,role:R.length===0?"ticker":"credits"})}),s.pumpCar){let w=bu(t,"sedan","carPump","PumpCar",a);w.group.position.set(Vf.x,st.apron,Vf.z),w.group.rotation.y=Math.PI/2,b.push(w.group)}if(s.keiTruck){let w=bu(t,"kei","carKei","KeiTruck",a);w.group.position.set(Wf.x,st.road,Wf.z),w.group.rotation.y=-Math.PI/2,b.push(w.group)}return{ground:m,canopy:y,pylon:S,motel:v,lamp:A,truck:T,andons:R,cars:Pe("Cars",...b),islands:pv(t),props:vv(t)}}),{ground:c,canopy:h,pylon:d,motel:u,lamp:f,truck:p,andons:x}=l;this.world.name="Station/world",this.world.add(c.group,h.group,l.islands,d.group,u.group,f.group,p.group,l.cars,l.props),this.world.traverse(m=>{if(!(m instanceof Ae)||Array.isArray(m.material))return;let y=m.material.name.startsWith("machi:glow"),S=!m.material.transparent&&(m.name.startsWith("Canopy/")||m.name==="Truck/box");(y||S)&&m.layers.enable(Dn)}),this.surfaces={road:[c.roadSurface],lot:c.lotSurfaces},this.puddles={offset:s.puddleOffset,amount:s.puddleAmount},Bs(this.world),this.lights=new vu(n,t,f.head,u.glow),this.signs=new yu(t,n,{screen:{position:new _(ni.x,ni.y,ni.z),rotationY:0,width:ni.width,height:ni.height},andons:x,canopy:[h.signFront,h.signRight],pylon:d.faces,motel:{tall:u.tall,name:u.name,vacancy:u.vacancy,bulbs:u.bulbs}}),this.signs.group.traverse(m=>{m instanceof Ae&&m.layers.enable(Dn)});let g=ou(Bn.half);this.traffic=yr(r,()=>new Fo(t,n,g,Sv,st.road)),this.nobori=new Do(t,[1.45,1.95,2.45].map(m=>({x:m,y:st.apron,z:.15,rotationY:.4}))),this.lightCones=new es(t,n,[{apex:f.head,target:new _(f.head.x-.4,st.road,f.head.z-.6),radius:1.6,gain:1}]),this.steam=new ts(t,n,[{position:p.exhaust,puffs:5,period:3.2,size:.55},{position:new _(-2.6,st.road+.02,(Kn.lanes[0]+Kn.lanes[1])/2+.4),puffs:6,period:4.6,size:.9}]),this.root.add(this.world,this.lights.group,this.signs.group,this.traffic.group,this.nobori.group,this.lightCones.mesh,this.steam.mesh),this.weather={half:Bn.half,groundY:st.apron*.5,roofs:[{x0:it.x0-.05,z0:it.z0-.05,x1:it.x1+.05,z1:it.z1+.05,y:it.top},{x0:on.rear,z0:on.z0,x1:on.boxFront,z1:on.z1,y:on.boxTop},{x0:on.cabBack,z0:on.z0,x1:on.front,z1:on.z1,y:on.cabTop}],drips:vA(),glints:[{position:new _(f.head.x-.3,2.4,f.head.z-.5),radius:1.7},{position:new _((it.x0+it.x1)/2,2,it.z1+.6),radius:2.2},{position:u.glow.clone(),radius:1.6}],windYaw:s.windYaw,windSlant:s.windSlant},this.framing={points:yv(),view:{...rl}},this.glowA=new qe((it.x0+it.x1)/2,0,(it.z0+it.z1)/2+1,3.6),this.glowB=new qe(f.head.x-.4,0,f.head.z-.6,2.3),this.syncColors(),e.invalidateShadows()}context;root=new nt;framing;weather;reflectionPlaneY=.04;rebuildsForSeed=!0;surfaces;puddles;focusPoint=new _(ni.x,ni.y,ni.z);world=new nt;lights;signs;traffic;nobori;lightCones;steam;textures=[];glowA;glowB;variation;setContent(e){this.signs.setContent(e);let{palette:t}=e;this.nobori.paint({font:e.font,fallbacks:e.fallbacks,faces:[{background:t.brand[0],ink:"#ffffff",text:"\u30BB\u30EB\u30D5"},{background:t.brand[2],ink:"#ffffff",text:"\u6D17\u8ECA",icon:e.icons[0]},{background:t.brand[1],ink:t.signText,text:"\u706F\u6CB9"}]})}swapSong(e,t){this.setContent(t)}direct(e){let{songTime:t,ambientTime:n,chorus:r,staticMode:s,environment:o,look:a}=e;e.targetChanged?this.signs.showBoard(e.target,e.lines,e.immediate,e.showText):e.preheat&&this.signs.preheat(e.preheat,e.lines,e.showText);let l=s?1:Pi(n+1.7,`${e.seed}:canopy`,.4),c=s?1:Pi(n+4.2,`${e.seed}:lamp`,.45),h=a.streetLamps*(.75+.25*c),{beat:d}=e,u=(.85+.15*l)*(1+.08*r)*a.artificial*d.warm,f=a.artificial*(.8+.2*e.flicker);this.lights.setLevels({canopy:u,lamp:h,neon:f*d.neon,screen:(1-.8*o.daylight)*(1+.2*r),pools:(1-.85*o.daylight)*(1+d.thump)});let p=this.context.materials;p.setGlowLevel("canopyLight",.4+.6*u),p.setGlowLevel("lampHead",.15+.85*a.streetLamps),p.setGlowLevel("motelNeon",f*kn(d,2)),p.setGlowLevel("marker",.5+.5*a.artificial),p.setGlowLevel("carHead",.12+.88*(1-o.daylight)),p.setGlowLevel("carTail",.3+.7*(1-o.daylight)),p.setGlowLevel("hazard",!s&&this.variation.hazardStall>=0&&xA(n,e.seed)?1:.06),this.traffic.group.visible=!s,this.traffic.update(n,e.seed,e.trafficChance),this.nobori.update(n,.35+.65*Math.min(1,e.rain)),this.lightCones.update(n,h*(1-.6*o.daylight)),this.steam.update(n,e.atmosphere.wind);let x=1-.85*o.daylight,g=e.atmosphere;g.glowA.copy(this.glowA),g.glowB.copy(this.glowB),g.glowColorA.copy(this.context.blend.get("canopyLight")).multiplyScalar(.5*u*x),g.glowColorB.copy(this.context.blend.get("streetLight")).multiplyScalar(.42*h*x),this.signs.update({songTime:t,ambientTime:n,delta:e.delta,staticMode:s,chorus:r,audio:e.audio,flicker:e.flicker,artificial:a.artificial,lineIndex:e.target.kind==="line"?e.target.index:-1,beat:d})}syncColors(){this.context.materials.syncColors(),this.lights.sync(),this.traffic.syncColors(),this.lightCones.syncColors(),this.steam.syncColors()}get busy(){return this.signs.busy}nextCar(e,t,n){for(let r=e;r<e+120;r+=.04){let s=Lo(r,t,Sv,n);if(s&&Math.abs(s.distance-ol)<.3)return r}return null}dispose(){let e=new Set(this.context.geometryCache.values());this.root.traverse(t=>{(t instanceof Ae||t instanceof Hi||t instanceof zi)&&e.add(t.geometry)}),e.forEach(t=>t.dispose()),this.lights.dispose(),this.signs.dispose(),this.traffic.dispose(),this.nobori.dispose(),this.lightCones.dispose(),this.steam.dispose(),this.textures.forEach(t=>t.dispose()),this.context.materials.dispose(),this.root.removeFromParent()}},Ev={resolveArt:mA,create:i=>new qf(i)};var Us={konbini:Px,station:Ev,kowloon:$x};var _v=()=>!1;var Zf={getState:()=>({})};var Mu=new Map,jf=new Set,Tv=()=>jf.forEach(i=>i()),wv=(i,e)=>{Mu.get(i)!==e&&(Mu.set(i,e),Tv())},Av=i=>{Mu.delete(i)&&Tv()},Rv=i=>(jf.add(i),()=>{jf.delete(i)}),Cv=()=>{let i=0;return Mu.forEach(e=>{i=Math.max(i,e)}),i};var Jf=new Map,yA=new Set,Pv=()=>yA.forEach(i=>i()),Lv=(i,e)=>{Jf.get(i)!==e&&(Jf.set(i,e),Pv())},Iv=i=>{Jf.delete(i)&&Pv()};var al=i=>{if(i.aborted)throw new DOMException("Aborted","AbortError")},Dv=i=>[i.backgroundColor,i.primaryColor,i.accentColor,i.secondaryColor,(i.wordColors??[]).map(e=>`${e.word}=${e.color}`).join(","),(i.lyricsIcons??[]).join(","),i.fontStyle,i.fontFamily??"",(i.fontFamilyStack??[]).join(","),String(i.fontWeight??""),i.name??"",i.description??"",i.animationIntensity].join("|"),bA={calm:.7,normal:1,chaotic:1.3},Bv={calm:.4,normal:.6,chaotic:.78},Fv=2500,Nv=1e4,MA=150,SA=2.5,Ov=Math.PI/180,EA=3e4,_A=.18,TA=.32,wA=new re(1,1,1),Qf=(i,e,t,n)=>i.copy(e).lerp(t,n),Uv=i=>[i.renderScale,i.antialias,i.shadows,i.reflections,i.glow,i.adaptive].join("|"),Su=class i{constructor(e){this.options=e;this.paused=e.paused,this.staticMode=e.staticMode,this.showText=e.showText,this.song=e.song,this.theme=e.theme,this.tuning=e.tuning,this.globalQuality=e.renderQuality,this.themeSignature=Dv(e.theme),this.renderQuality=this.resolveQuality(),this.pixelRatio=this.renderQuality.pixelRatio,this.renderer=new bh({antialias:!1,alpha:e.transparent,powerPreference:"high-performance",stencil:!1}),this.renderer.setPixelRatio(this.pixelRatio),this.renderer.outputColorSpace=Gt,this.renderer.toneMapping=ys,this.renderer.toneMappingExposure=1,this.renderer.shadowMap.enabled=!0,this.renderer.shadowMap.type=vs,this.renderer.shadowMap.autoUpdate=!1,this.renderer.info.autoReset=!1,this.renderer.debug.checkShaderErrors=!1;let t=this.renderer.domElement;t.style.position="absolute",t.style.inset="0",t.style.width="100%",t.style.height="100%",t.style.display="block",t.style.visibility="hidden",t.addEventListener("webglcontextlost",this.onContextLost),e.host.appendChild(t);let n=Po(e.tuning,e.song.seed);this.blend=new Zh(Ls(e.theme,e.song.seed,Us[n].resolveArt)),this.materials=new Va(this.blend,this.snow),this.lightningTimes=cf(e.song.lines),this.environmentTarget=this.resolveEnvironmentTarget(),this.environment=df(this.environmentTarget),this.look=Lh(this.environment),this.ground=new Bh(this.materials,this.blend,this.snow);let r=this.renderQuality;this.skyLights=new Qh(this.blend,r.shadowMapSize),this.scene.add(this.skyLights.group),this.reflection=new Yh(.06,r.reflectionScale||.3),this.ground.uniforms.uReflection.value=this.reflection.target.texture,this.ground.setReflections(r.reflectionScale>0),this.post=new Xh(this.renderer,this.scene,this.camera.camera,r,e.transparent),this.scene.background=e.transparent?null:this.sky.texture,this.camera.onCommit=s=>this.options.onViewChange?.(s,this.stageId),this.camera.onWake=()=>this.wake(),this.camera.setMotion(e.tuning.motion,e.tuning.motionSpeed),e.previewMode||this.attachGyro(),this.resizeObserver=new ResizeObserver(this.onResize),this.resizeObserver.observe(e.host),this.resize(e.host.clientWidth,e.host.clientHeight),this.clock.paused=this.paused||this.staticMode}options;renderer;scene=new ps;camera=new wh;unsubscribeGyro=null;unsubscribeGyroStore=null;clock=new Ah;blend;materials;skyLights;sky=new Jh;ground;reflection;post;stage;stageContext;stageId;weather;snow=lg();environmentTarget;environment;look;environmentDirty=!0;clockTimer=0;fade=1;fadePhase="idle";pendingScene=null;holding=!0;songChangedWhileBuilding=!1;lifetime=new AbortController;scratchColor=new re;scratchColorB=new re;lightningTimes=[];beat=R0();kickRings=new Float32Array(qt.ripple.max*2);debugDrumHits=null;degrade=0;renderQuality;qualityCheckedAt=0;degradeState=gf();degradeScreen="";settleUntil=Number.NaN;analysisSeenAt=Number.NEGATIVE_INFINITY;size={width:1,height:1};audio=new Ch;boardTarget=null;chorus=0;signRepaintTimer=0;atmosphere={time:0,mistColor:new re,mistAmount:.2,cloudColor:new re,cloudAmount:1,stars:0,haze:0,lightning:0,glowA:new qe,glowColorA:new re,glowB:new qe,glowColorB:new re,wind:new Y};resizeObserver;raf=0;disposed=!1;paused;staticMode;showText;song;theme;tuning;globalQuality;themeSignature;pixelRatio;wantsFrame=!0;frameTimes=[];lastFrameAt=0;lastCalls=0;checkedProgramCount=0;lastTriangles=0;static async create(e){al(e.signal);let t=new i(e);try{await Ga(),al(e.signal);let n=await t.loadScene(Po(e.tuning,e.song.seed),e.signal);if(al(e.signal),!n)throw new DOMException("Aborted","AbortError");t.start()}catch(n){throw t.destroy(),n}return t}attachGyro(){let e=()=>{let t=q0("machi");if(this.camera.setGyro(t),!t){this.unsubscribeGyro?.(),this.unsubscribeGyro=null;return}this.unsubscribeGyro??=j0(n=>this.camera.setGyroOffsets(n))};e(),this.unsubscribeGyroStore=Z0.subscribe(e)}start(){this.holding=!1,this.reportDegrade(),this.options.previewMode||this.camera.attach(this.renderer.domElement),this.clockTimer=window.setInterval(this.onClockCheck,EA),this.renderFrame(performance.now()),this.renderer.domElement.style.visibility="",this.wake()}sceneContent(e=Ls(this.theme,this.song.seed,Us[this.stageId].resolveArt)){return{song:this.song,theme:this.theme,palette:e,font:{stack:S0(this.theme),weight:E0(this.theme,700)},icons:b0(this.theme.lyricsIcons),fallbacks:this.options.fallbackIcons}}mountScene(e){this.buildStage(e),this.fillStage()}async loadScene(e,t=this.lifetime.signal){return this.buildStage(e),await Ga(),this.disposed||(al(t),this.fillStage(),await Ga(),this.disposed)||(al(t),this.compilePrograms(),await mg(this.renderer,t),this.disposed)?!1:(pf(this.renderer),!0)}compilePrograms(){let e=this.camera.camera;ws(this.renderer,this.post.sceneTarget,this.scene,e,this.scene,t=>t.layers.test(e.layers)),this.renderQuality.reflectionScale>0&&this.reflection.compile(this.renderer,this.scene),this.post.compile()}buildStage(e){this.stage&&(this.stage.dispose(),this.weather.group.removeFromParent(),this.weather.dispose());let t=Us[e],n=Ls(this.theme,this.song.seed,t.resolveArt);this.blend.setTarget(n,!this.stage||this.staticMode),this.stageId=e,this.songChangedWhileBuilding=!1,this.stageContext={materials:new Va(this.blend,this.snow,e),blend:this.blend,geometryCache:new Map,song:this.song,previewMode:this.options.previewMode,invalidateShadows:()=>this.skyLights.invalidateShadows()};let r=t.create(this.stageContext);this.stage=r,r.surfaces.road.forEach(s=>{s.material=this.ground.asphalt}),r.surfaces.lot.forEach(s=>{s.material=this.ground.concrete}),this.ground.uniforms.uPuddleOffset.value.set(r.puddles.offset[0],r.puddles.offset[1]),this.ground.uniforms.uPuddleAmount.value=r.puddles.amount,this.scene.add(r.root),this.weather=new qh(this.stageContext.materials,this.blend,r.weather,this.options.previewMode?{rain:800,splash:160,snow:500}:{rain:2e3,splash:560,snow:1400}),this.scene.add(this.weather.group),cg(this.snow,r.weather.roofs),this.atmosphere.wind.set(Math.sin(r.weather.windYaw),Math.cos(r.weather.windYaw)).multiplyScalar(.06),this.reflection.planeY=r.reflectionPlaneY,this.camera.setFraming(r.framing,this.customView(e))}fillStage(){let e=this.stageId;Lv(this,e),this.options.onSceneShown?.(e),this.stage.setContent(this.sceneContent()),this.boardTarget=null,this.environmentDirty=!0,this.syncColors(),this.skyLights.invalidateShadows(),this.wantsFrame=!0}requestScene(e,t=this.options.previewMode){if(t&&this.fadePhase!=="building"){this.pendingScene=null,this.fadePhase="idle",this.fade=1,this.mountScene(e),this.compilePrograms();return}this.pendingScene=e,this.fadePhase!=="building"&&(this.fadePhase="out",this.wantsFrame=!0,this.wake())}async switchScene(){try{for(await Ga();this.pendingScene&&!this.disposed;){let e=this.pendingScene;if(this.pendingScene=null,!await this.loadScene(e))return}}catch(e){if(this.disposed)return;console.warn("[Machi] scene switch failed",e),this.pendingScene=null}if(!this.disposed){if(this.songChangedWhileBuilding){this.songChangedWhileBuilding=!1;let e=Ls(this.theme,this.song.seed,Us[this.stageId].resolveArt);this.blend.setTarget(e,this.staticMode),this.stage.swapSong(this.song,this.sceneContent(e)),this.boardTarget=null}this.fadePhase="in",this.wantsFrame=!0,this.wake()}}stepFade(e){let t=Math.min(e,.03333333333333333);this.fadePhase==="out"?(this.fade=Math.max(0,this.fade-t/_A),this.fade===0&&(this.pendingScene?(this.fadePhase="building",this.switchScene()):this.fadePhase="in")):this.fadePhase==="in"&&(this.fade=Math.min(1,this.fade+t/TA),this.fade===1&&(this.fadePhase="idle"))}customView(e){return this.tuning.camera==="custom"?this.tuning.views[e]:null}get targetSceneId(){return this.pendingScene??this.stageId}onContextLost=e=>{e.preventDefault(),console.warn("[Machi] WebGL context lost, rebuilding the runtime"),this.stopLoop(),this.options.onContextLost()};onResize=e=>{let t=e[0];t&&(this.resize(t.contentRect.width,t.contentRect.height),this.wake())};resize(e,t){let n=Math.max(1,Math.round(e)),r=Math.max(1,Math.round(t));this.size={width:n,height:r},this.renderer.setSize(n,r,!1),this.camera.setAspect(n,r),this.post.setSize(),this.reflection.setSize(n*this.pixelRatio,r*this.pixelRatio),this.wantsFrame=!0}resolveQuality(e=this.degrade){return Pg(this.tuning.quality,{degrade:e,devicePixelRatio:window.devicePixelRatio||1,previewMode:this.options.previewMode,global:this.globalQuality})}applyQuality(){let e=this.resolveQuality();this.renderQuality=e,this.pixelRatio=e.pixelRatio,this.renderer.setPixelRatio(e.pixelRatio),e.reflectionScale>0&&this.reflection.setScale(e.reflectionScale,this.size.width*e.pixelRatio,this.size.height*e.pixelRatio),this.ground.setReflections(e.reflectionScale>0),this.skyLights.setShadowMapSize(e.shadowMapSize),this.post.setQuality(e),this.resize(this.size.width,this.size.height),this.frameTimes.length=0,this.degradeState={...this.degradeState,slowChecks:0},this.settleUntil=performance.now()+Nv,this.reportDegrade(),this.wake()}adaptQuality(e){if(this.options.previewMode||!this.tuning.quality.adaptive)return;if(_v(e)&&(this.analysisSeenAt=e),Number.isNaN(this.settleUntil)&&(this.settleUntil=e+Nv),e<this.settleUntil||this.clock.paused||document.visibilityState!=="visible"||e-this.analysisSeenAt<Fv){this.frameTimes.length=0,this.degradeState.slowChecks!==0&&(this.degradeState={...this.degradeState,slowChecks:0}),this.qualityCheckedAt=e;return}if(e-this.qualityCheckedAt<Fv||this.frameTimes.length<60)return;this.qualityCheckedAt=e;let{screen:t}=window,n=Zf.getState().visualizerFrameRate,r=`${t.width}x${t.height}@${window.devicePixelRatio}:${t.availLeft??0},${t.availTop??0}|${n}`;if(r!==this.degradeScreen){let c=this.degradeScreen!=="";if(this.degradeScreen=r,this.degradeState=gf(),c){this.frameTimes.length=0;return}}let{state:s,degrade:o,average:a,threshold:l}=Cg(this.degradeState,this.frameTimes);this.degradeState=s,o&&(this.resolveQuality(this.degrade+1).degrade<=this.renderQuality.degrade||(this.degrade+=1,this.applyQuality(),console.info(`[Machi] frame time ${a.toFixed(1)} ms (threshold ${l.toFixed(1)} ms), degraded ${this.degrade} step(s)`)))}applyEnvironmentColors(){let{daylight:e,snowCover:t}=this.environment,{overcast:n}=this.look,r=this.scratchColor,s=this.scratchColorB,o=Xi.dusk;["skyTop","skyBottom","hemiSky","hemiGround","moon"].forEach(a=>{e<=o?Qf(r,this.blend.raw(a),this.blend.raw(`${a}Dusk`),e/o):Qf(r,this.blend.raw(`${a}Dusk`),this.blend.raw(`${a}Day`),(e-o)/(1-o));let l=r.r*.2126+r.g*.7152+r.b*.0722;s.setRGB(l,l,l).multiplyScalar(a==="moon"?1:.9+.35*e),r.lerp(s,n*(a==="moon"?.45:.7)),a==="hemiGround"&&r.lerp(s.setRGB(.55,.6,.7).multiplyScalar(.35+.65*e),t*.5),this.blend.setDerived(a,r)})}syncColors(){this.applyEnvironmentColors(),this.materials.syncColors(),this.skyLights.sync(),this.sky.paint(this.blend.get("skyTop"),this.blend.get("skyBottom")),this.ground.syncColors(),this.weather.syncColors(),this.stage.syncColors()}wake(){this.disposed||this.raf||this.holding||this.fadePhase==="building"||(this.clock.resync(),this.raf=requestAnimationFrame(this.frame))}stopLoop(){this.raf&&cancelAnimationFrame(this.raf),this.raf=0}frame=e=>{if(this.raf=0,this.disposed||this.holding||this.fadePhase==="building"||(this.renderFrame(e),this.raf))return;(!this.clock.paused||this.camera.busy||this.stage.busy||this.wantsFrame||this.environmentMoving||this.fadePhase!=="idle")&&(this.raf=requestAnimationFrame(this.frame))};renderFrame(e){if(this.clock.tick(e),this.wantsFrame=!1,this.lastFrameAt>0){let o=e-this.lastFrameAt;o>0&&o<100&&(this.frameTimes.push(o),this.frameTimes.length>120&&this.frameTimes.shift())}this.lastFrameAt=e,this.stepFade(this.clock.realDelta),this.camera.update(this.clock.realDelta,this.clock.delta),this.stepEnvironment(this.clock.realDelta),(this.blend.step(this.clock.realDelta)||this.environmentDirty)&&(this.environmentDirty=!1,this.syncColors(),this.wantsFrame=!0),this.direct(),this.renderer.info.reset(),this.skyLights.moon.shadow.needsUpdate&&(this.renderer.shadowMap.needsUpdate=!0);let t=this.camera.camera;this.environment.wetness>.02&&this.renderQuality.reflectionScale>0&&(this.reflection.render(this.renderer,this.scene,t),this.ground.uniforms.uReflectMatrix.value.copy(this.reflection.textureMatrix));let n=(t.top-t.bottom)/t.zoom/Math.max(1,this.size.height*this.pixelRatio),r=t.zoom/this.camera.defaultView.zoom;this.post.render(n,this.camera.focusDistance,this.atmosphere,{focus:this.focusDepth(),..._g(this.tuning,r),aberration:.014,vignette:.55,grain:.032,fade:this.fade}),this.adaptQuality(e);let s=this.renderer.info.programs?.length??0;s!==this.checkedProgramCount&&(this.checkedProgramCount=s,pf(this.renderer)),this.lastCalls=this.renderer.info.render.calls,this.lastTriangles=this.renderer.info.render.triangles,this.camera.rendered()}resolveEnvironmentTarget(){return ig(hf(this.tuning.timeOfDay,new Date),uf(this.tuning.weather,this.song.seed))}refreshEnvironmentTarget(e=this.staticMode){this.environmentTarget=this.resolveEnvironmentTarget(),e&&(this.environment=df(this.environmentTarget),this.look=Lh(this.environment),this.skyLights.invalidateShadows()),this.environmentDirty=!0,this.wantsFrame=!0,this.wake()}onClockCheck=()=>{if(this.tuning.timeOfDay!=="auto"||this.disposed)return;let e=hf("auto",new Date);Math.abs(e-this.environmentTarget.daylight)>.001&&this.refreshEnvironmentTarget()};stepEnvironment(e){let t=rg(this.environment,this.environmentTarget,Math.min(e,.1));sg(t,this.environment)||(this.environment=t,this.look=Lh(t),this.environmentDirty=!0,t.daylight===this.environmentTarget.daylight&&this.skyLights.settleShadows())}get environmentMoving(){let e=this.environmentTarget,t=this.environment;return t.daylight!==e.daylight||t.rain!==e.rain||t.snow!==e.snow||t.fog!==e.fog||t.wetness!==Math.max(e.rain,e.fog*.35)||t.snowCover!==e.snow}direct(){let e=this.options.currentTime.get(),t=this.stepBeat(e),n=this.song.lines,r=this.showText?$0(n,e):{kind:"card"},s=!eg(this.boardTarget,r),o=null;if(s)this.boardTarget=r,this.wantsFrame=!0;else if(r.kind==="line"&&!this.clock.paused){let S=n[r.index+1];S&&S.startTime-e<SA&&(o={kind:"line",index:r.index+1})}let a=tg(n,r);this.chorus+=(a-this.chorus)*(1-Math.exp(-this.clock.delta*2.5)),this.staticMode&&(this.chorus=a);let l=this.clock.paused?this.audio.step(0,0):this.audio.step(this.options.audioPower.get(),this.clock.delta),c=this.staticMode?1:Pi(this.clock.elapsed,this.song.seed),h=bA[this.theme.animationIntensity]??1,d=this.environment,u=this.look,f=d.rain*(.62+.22*l+.12*this.chorus)*h,p=this.camera.camera,x=this.size.height*this.pixelRatio/((p.top-p.bottom)/p.zoom);this.weather.update({time:this.clock.elapsed,rain:f,snow:d.snow*(.75+.25*h),wetness:d.wetness,glint:1-.9*d.daylight,pixelsPerUnit:x});let g=this.staticMode||d.rain<.5?0:ng(this.lightningTimes,e)*d.rain;this.skyLights.update({daylight:d.daylight,sunIntensity:u.sunIntensity,hemiIntensity:u.hemiIntensity,flash:g}),this.post.setGlow(u.bloom*t.bloom,u.streaks);let m=this.atmosphere;m.lightning=g,m.time=this.clock.elapsed;let y=this.blend.get("skyBottom");m.mistColor.copy(y).multiplyScalar(1.35-.4*d.daylight),m.mistAmount=u.mist+.06*Math.min(1,f),Qf(this.scratchColor,y,this.blend.get("moon"),.25).multiplyScalar(.7),this.scratchColorB.copy(y).lerp(wA,.55-.25*u.overcast).multiplyScalar(.55),m.cloudColor.copy(this.scratchColor).lerp(this.scratchColorB,d.daylight),m.cloudAmount=u.clouds,m.stars=u.stars,m.haze=u.haze,this.ground.uniforms.uTime.value=this.clock.elapsed,this.ground.uniforms.uRain.value=d.rain>.02?Math.min(1,.45+.5*f):0,this.ground.uniforms.uWet.value=d.wetness,this.snow.uMachiSnow.value=d.snowCover,this.snow.uMachiWet.value=d.wetness,this.snow.uMachiViewUp.value.set(0,1,0).transformDirection(p.matrixWorldInverse),this.stage.direct({songTime:e,ambientTime:this.clock.elapsed,delta:this.clock.delta,staticMode:this.staticMode,immediate:this.staticMode||this.clock.paused,showText:this.showText,seed:this.song.seed,lines:n,target:r,targetChanged:s,preheat:o,chorus:this.chorus,audio:l,flicker:c,rain:f,trafficChance:Bv[this.theme.animationIntensity]??.6,environment:d,look:u,pixelsPerUnit:x,atmosphere:m,beat:t})}stepBeat(e){let t=C0(this.beat),n=this.clock.paused,r=this.stage.focusPoint;if(!m0(Zf.getState().smartBeat))return sf(null,0,0,this.kickRings),this.ground.setKicks(r.x,r.z,this.kickRings),n||!this.tuning.simulatedBeat||(N0(this.clock.elapsed,1,t),k0(this.clock.elapsed,1,t)),t;let s=n?0:Ua(vo.machiNeonPulse),o=n?0:Ua(vo.machiDrumRipple),a=n?0:Ua(vo.machiScreenFlash),l=g0(),c=l.time??e;s>0&&y0()&&F0(x0(),c,s,v0(),t);let h=null;(o>0||a>0)&&(h=O0(this.debugDrumHits??f0(l.key),c)),t.thump=sf(h,c,o,this.kickRings)*(1-P0(this.environment.wetness)),H0(h,c,a,t);let d=n?0:Ua(vo.machiNeonGlow);if(d>0){let u=Math.min(1,p0(vo.machiNeonGlow)*1.6)*.6*d;t.bloom+=u,t.neon+=u*.5}return this.ground.setKicks(r.x,r.z,this.kickRings),t}repaintSigns(){window.clearTimeout(this.signRepaintTimer),this.signRepaintTimer=0,this.stage.setContent(this.sceneContent()),this.boardTarget=null,this.wantsFrame=!0}swapSong(e){let t=e.seed!==this.song.seed;this.song=e,this.lightningTimes=cf(e.lines),this.refreshEnvironmentTarget();let n=Po(this.tuning,e.seed);if(n!==this.targetSceneId||t&&this.stage.rebuildsForSeed)this.requestScene(n);else if(this.fadePhase==="building")this.songChangedWhileBuilding=!0;else if(!this.pendingScene){let r=Ls(this.theme,e.seed,Us[n].resolveArt);this.blend.setTarget(r,this.staticMode),this.stage.swapSong(e,this.sceneContent(r)),this.boardTarget=null}this.wantsFrame=!0,this.wake()}setTheme(e){let t=Dv(e);this.theme=e,t!==this.themeSignature&&(this.themeSignature=t,this.blend.setTarget(Ls(e,this.song.seed,Us[this.stageId].resolveArt),this.staticMode),this.staticMode&&this.syncColors(),window.clearTimeout(this.signRepaintTimer),this.signRepaintTimer=window.setTimeout(()=>{this.disposed||(this.repaintSigns(),this.wake())},MA),this.wake())}focusDepth(){let e=this.tuning;if(e.focus==="lyrics")return this.camera.depthOf(this.stage.focusPoint);let t=this.camera.focusDistance;return e.focus==="manual"?t+e.focusOffset:t}setTuning(e){let t=this.tuning;if(t!==e){if(this.tuning=e,t.scene!==e.scene){let n=Po(e,this.song.seed);n!==this.targetSceneId&&this.requestScene(n)}(t.timeOfDay!==e.timeOfDay||t.weather!==e.weather)&&this.refreshEnvironmentTarget(),this.camera.setCustom(this.customView(this.stageId)),this.camera.setMotion(e.motion,e.motionSpeed),Uv(t.quality)!==Uv(e.quality)&&(this.degrade=0,this.degradeState={...this.degradeState,degradedAverage:0},this.applyQuality()),this.wantsFrame=!0,this.wake()}}setRenderQuality(e){let t=this.globalQuality;if(t.scale===e.scale&&t.antialias===e.antialias)return;this.globalQuality=e;let{renderScale:n,antialias:r}=this.tuning.quality;n!=="global"&&r!=="global"||(this.degrade=0,this.degradeState={...this.degradeState,degradedAverage:0},this.applyQuality())}reportDegrade(){this.options.previewMode||wv(this,this.renderQuality.degrade)}setPaused(e){this.paused=e,this.clock.paused=this.paused||this.staticMode,this.wake()}setStaticMode(e){this.staticMode=e,e&&this.refreshEnvironmentTarget(!0),this.clock.paused=this.paused||this.staticMode,this.wake()}setShowText(e){this.showText!==e&&(this.showText=e,this.boardTarget=null,this.wantsFrame=!0,this.wake())}renderOnce(){this.wantsFrame=!0,this.wake()}installDebugHook(){window.__machiDebug={setView:(e,t,n)=>{this.camera.placeAt({azimuth:e*Ov,elevation:t*Ov,zoom:n??this.camera.defaultView.zoom}),this.renderFrame(performance.now())},resetView:()=>{this.camera.placeAtRest(),this.renderFrame(performance.now())},cameraOffset:()=>this.camera.offset(),renderAt:(e,t)=>{this.options.currentTime.set(e),t!==void 0&&(this.clock.elapsed=t),this.renderFrame(performance.now())},nextCar:e=>this.stage.nextCar?.(e,this.song.seed,Bv[this.theme.animationIntensity]??.6)??null,setTuning:(e,t=!1)=>{let n=Po({...this.tuning,...e},this.song.seed);!t&&n!==this.targetSceneId&&this.requestScene(n,!0),this.setTuning({...this.tuning,...e}),t||this.refreshEnvironmentTarget(!0),this.renderFrame(performance.now())},environment:()=>({...this.environment}),setDrumHits:e=>{this.debugDrumHits=e,this.renderFrame(performance.now())},stats:()=>{let e=this.frameTimes.length?this.frameTimes.reduce((t,n)=>t+n,0)/this.frameTimes.length:0;return{scene:this.stageId,daylight:Math.round(this.environment.daylight*100)/100,weather:uf(this.tuning.weather,this.song.seed),calls:this.lastCalls,triangles:this.lastTriangles,geometries:this.renderer.info.memory.geometries,textures:this.renderer.info.memory.textures,programs:this.renderer.info.programs?.length??0,frameMs:Math.round(e*100)/100,pixelRatio:this.pixelRatio,antialias:this.renderQuality.antialias,samples:this.renderQuality.samples,degrade:this.renderQuality.degrade,showText:this.showText?1:0}},runtime:this}}destroy(){if(this.disposed)return;this.disposed=!0,this.lifetime.abort(),this.stopLoop(),window.clearTimeout(this.signRepaintTimer),window.clearInterval(this.clockTimer),this.resizeObserver.disconnect(),this.unsubscribeGyro?.(),this.unsubscribeGyro=null,this.unsubscribeGyroStore?.(),this.unsubscribeGyroStore=null,this.camera.dispose(),Iv(this),Av(this);let e=this.renderer.domElement;e.removeEventListener("webglcontextlost",this.onContextLost),this.stage?.dispose(),this.weather?.dispose(),this.materials.dispose(),this.skyLights.dispose(),this.reflection.dispose(),this.post.dispose(),this.sky.dispose(),this.renderer.dispose(),this.renderer.forceContextLoss(),e.remove(),window.__machiDebug?.runtime===this&&delete window.__machiDebug}};function cl(i){let e=Number.isFinite(i)?i:0;return{get:()=>e,set:t=>{e=Number.isFinite(t)?t:0}}}function Hv(i){let e=i&&typeof i=="object"?i:{},t=n=>cl(typeof e[n]=="number"?Math.max(0,Math.min(1,e[n])):0);return{bass:t("bass"),lowMid:t("lowMid"),mid:t("mid"),vocal:t("vocal"),treble:t("treble")}}function AA(i,e){if(!(!e||typeof e!="object"))for(let t of["bass","lowMid","mid","vocal","treble"])typeof e[t]=="number"&&i[t].set(Math.max(0,Math.min(1,e[t])))}function tp(i){let e=i&&typeof i=="object"?i:{},t=Array.isArray(e.lines)?e.lines.filter(Boolean).map(n=>({...n,words:Array.isArray(n.words)?n.words:[],startTime:Number.isFinite(n.startTime)?n.startTime:0,endTime:Number.isFinite(n.endTime)?n.endTime:0,fullText:typeof n.fullText=="string"?n.fullText:""})):[];return{seed:e.seed??"machi",lines:t,isInstrumental:!!e.isInstrumental,title:typeof e.title=="string"?e.title:"",artist:typeof e.artist=="string"?e.artist:"",album:typeof e.album=="string"?e.album:""}}function np(i){let e=i&&typeof i=="object"?i:{};return{name:typeof e.name=="string"?e.name:"machi",backgroundColor:typeof e.backgroundColor=="string"?e.backgroundColor:"#050508",primaryColor:typeof e.primaryColor=="string"?e.primaryColor:"#ffffff",accentColor:typeof e.accentColor=="string"?e.accentColor:"#ff8a3d",secondaryColor:typeof e.secondaryColor=="string"?e.secondaryColor:"#2a3555",fontStyle:e.fontStyle==="serif"||e.fontStyle==="mono"?e.fontStyle:"sans",fontFamily:typeof e.fontFamily=="string"?e.fontFamily:void 0,fontFamilyStack:Array.isArray(e.fontFamilyStack)?e.fontFamilyStack:void 0,fontWeight:typeof e.fontWeight=="number"||typeof e.fontWeight=="string"?e.fontWeight:void 0,animationIntensity:e.animationIntensity==="calm"||e.animationIntensity==="chaotic"?e.animationIntensity:"normal",wordColors:Array.isArray(e.wordColors)?e.wordColors:void 0,lyricsIcons:Array.isArray(e.lyricsIcons)?e.lyricsIcons:[],provider:typeof e.provider=="string"?e.provider:void 0,description:typeof e.description=="string"?e.description:void 0}}function ip(i){return i&&typeof i=="object"?{...Ya,...i}:{...Ya}}function RA(i){let e=[.5,.75,1,1.5,2],t=i&&typeof i=="object"?i:{},n=e.includes(t.scale)?t.scale:1,r=t.antialias==="auto"||t.antialias==="on"||t.antialias==="off"?t.antialias:"auto";return{scale:n,antialias:r}}function zv(i){return i instanceof Error?String(i.message||i):String(i)}var En=null,$f=null,Eu=cl(0),_u=cl(0),ep=Hv(void 0),Tu=null,ll=null,kv=!1;function hl(i){let e=window;try{e.webkit?.messageHandlers?.machiBridge?.postMessage?e.webkit.messageHandlers.machiBridge.postMessage(i):e.flutter_inappwebview?.callHandler?e.flutter_inappwebview.callHandler("machiBridge",i):e.chrome?.webview?.postMessage?e.chrome.webview.postMessage(i):e.parent&&e.parent!==e&&e.parent.postMessage(i,"*")}catch(t){console.error("[machi] postToHost failed",t)}}function CA(){hl({type:"machi:ready"})}function wu(i){hl({type:"machi:error",message:i})}function PA(){hl({type:"machi:contextLost"})}function LA(i,e){hl({type:"machi:degraded",steps:i,frameMs:e})}async function IA(i){if(!En){if(ll)return ll;if(kv){wu("runtime destroyed");return}return ll=(async()=>{try{let e=document.getElementById("host");if(!e)throw new Error("host div missing");let t=tp(i.song),n=np(i.theme),r=ip(i.tuning),s=RA(i.renderQuality);Eu=cl(typeof i.time=="number"?i.time:0),_u=cl(typeof i.audioPower=="number"?i.audioPower:0),ep=Hv(i.audioBands),Tu=new AbortController,$f={host:e,song:t,theme:n,tuning:r,renderQuality:s,currentTime:Eu,audioPower:_u,audioBands:ep,paused:!!i.paused,staticMode:!!i.staticMode,showText:i.showText!==!1,previewMode:!1,transparent:!!i.transparent,fallbackIcons:["Store","Umbrella","CloudRain","Moon"],onContextLost:PA,onSceneShown:o=>hl({type:"machi:sceneShown",scene:o}),signal:Tu.signal},En=await Su.create($f),CA()}catch(e){wu(zv(e))}finally{ll=null}})(),ll}}async function DA(i){await IA(i)}function BA(i){typeof i.time=="number"&&Eu.set(i.time),typeof i.audioPower=="number"&&_u.set(Math.max(0,Math.min(1,i.audioPower))),AA(ep,i.audioBands)}function FA(i){let e=i.data;if(!e||typeof e!="object"||typeof e.type!="string")return;let t=e;switch(t.type){case"machi:init":DA(t);break;case"machi:time":BA(t);break;case"machi:paused":En?.setPaused(!!t.value);break;case"machi:setStaticMode":En?.setStaticMode(!!t.value);break;case"machi:setShowText":En?.setShowText(!!t.value);break;case"machi:swapSong":En?.swapSong(tp(t.song));break;case"machi:setTheme":En?.setTheme(np(t.theme));break;case"machi:setTuning":En?.setTuning(ip(t.tuning));break;case"machi:renderOnce":En?.renderOnce();break;case"machi:destroy":Gv();break;default:break}}function Gv(){if(En)try{En.destroy()}catch(i){console.error("[machi] destroy failed",i)}En=null,$f=null,Tu?.abort(),Tu=null,kv=!0}Rv(()=>{let i=Cv();i>0&&LA(i,0)});window.addEventListener("message",FA);window.addEventListener("error",i=>wu(String(i.message||"window error")));window.addEventListener("unhandledrejection",i=>wu(zv(i.reason)));window.machi={setTime:i=>Eu.set(i),setAudioPower:i=>_u.set(i),setPaused:i=>En?.setPaused(i),setStaticMode:i=>En?.setStaticMode(i),setShowText:i=>En?.setShowText(i),swapSong:i=>En?.swapSong(tp(i)),setTheme:i=>En?.setTheme(np(i)),setTuning:i=>En?.setTuning(ip(i)),renderOnce:()=>En?.renderOnce(),destroy:Gv};
/*! Bundled license information:

three/build/three.core.js:
three/build/three.module.js:
  (**
   * @license
   * Copyright 2010-2026 Three.js Authors
   * SPDX-License-Identifier: MIT
   *)
*/
