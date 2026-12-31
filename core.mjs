export function iou(a,b){const w=Math.max(0,Math.min(a.x+a.w,b.x+b.w)-Math.max(a.x,b.x)),h=Math.max(0,Math.min(a.y+a.h,b.y+b.h)-Math.max(a.y,b.y)),s=w*h;return s/(a.w*a.h+b.w*b.h-s||1)}
export function normalize(box,W,H,label,score){if(![...box,W,H].every(Number.isFinite)||W<=0||H<=0)return null;const [x,y,w,h]=box,l=Math.max(0,Math.min(1,x/W)),t=Math.max(0,Math.min(1,y/H)),r=Math.max(0,Math.min(1,(x+w)/W)),b=Math.max(0,Math.min(1,(y+h)/H));return r>l&&b>t?{x:l,y:t,w:r-l,h:b-t,label,score:Number.isFinite(score)?score:null}:null}
export function smooth(prev,next,alpha=.78){const used=new Set();return next.map(n=>{if(n.label==="person"||n.label==="face")return n;let best=-1,over=.35;prev.forEach((p,i)=>{if(!used.has(i)&&p.label===n.label){const v=iou(p,n);if(v>over){over=v;best=i}}});if(best<0)return n;used.add(best);const p=prev[best];return {...n,x:p.x+(n.x-p.x)*alpha,y:p.y+(n.y-p.y)*alpha,w:p.w+(n.w-p.w)*alpha,h:p.h+(n.h-p.h)*alpha}})}
export function fit(w,h,W,H,mirror=false){const s=Math.min(W/w,H/h),dw=w*s,dh=h*s;return {x:(W-dw)/2,y:(H-dh)/2,w:dw,h:dh,mirror}}
export function mapBox(n,f){return {x:f.x+(f.mirror?1-n.x-n.w:n.x)*f.w,y:f.y+n.y*f.h,w:n.w*f.w,h:n.h*f.h}}
export function interval(ms,base){return Math.max(base,Math.min(1600,Math.round(ms*1.3)))}
export function expiry(ms){return Math.max(1100,Math.min(2200,Math.round(ms*1.4+350)))}
export function cropRegion(w,h,zoom){const z=Math.max(1,Math.min(2,zoom));return {x:(w-w/z)/2,y:(h-h/z)/2,w:w/z,h:h/z}}
export function uncrop(b,c,w,h){return {...b,x:(c.x+b.x*c.w)/w,y:(c.y+b.y*c.h)/h,w:b.w*c.w/w,h:b.h*c.h/h}}
export function isInspectClass(s){return ["cup","bottle","bowl","book","clock","vase","cell phone","remote","keyboard","mouse","laptop","tv","chair","couch","potted plant","toaster","microwave","oven","refrigerator","sink","backpack","handbag","suitcase","teddy bear","toothbrush","hair drier","scissors","spoon","fork","banana","apple","orange","broccoli","carrot","sandwich","pizza","donut","cake","dining table","bed"].includes(s)}
export function nextEdge(edge,ms){const levels=[320,416,480];const i=levels.indexOf(edge);const n=i<0?1:i;if(ms>220)return levels[Math.max(0,n-1)];if(ms<95)return levels[Math.min(2,n+1)];return levels[n]}
export function liveDelay(ms,base){return Math.max(16,Math.round(base-ms),Math.round(ms*.16))}
export function ema(old,value){return old>0?old*.75+value*.25:value}
