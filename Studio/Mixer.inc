// Native 29-point Settings icon, drawn on a 58-pixel Retina grid.
static void mixerPart(Rect r,float radius,id c){
 [c setFill];[[C(UIBezierPath)bezierPathWithRoundedRect:r cornerRadius:radius]fill];
}
static id mixerIcon(void){
 static id icon;
 if(icon)return icon;
 UIGraphicsBeginImageContextWithOptions((Point){29,29},0,2);
 id black=chromeColor(.035,.045,.06,1),silver=chromeColor(.89,.92,.96,1);
 mixerPart(R(0,0,29,29),5.5,black);
 mixerPart(R(.5,.5,28,28),5,silver);
 mixerPart(R(.5,1,28,27.5),5,chromeColor(.42,.46,.50,1));
 [[C(UIBezierPath)bezierPathWithRoundedRect:R(1.5,1.5,26,26) cornerRadius:4]addClip];
 for(int j=0;j<52;j++){
  float t=j/51.f;
  float v=.30f-.20f*t+(j<22?.105f:0)+((j*17)%7)*.005f;
  [chromeColor(v*.82f,v*.93f,v+.03f,1)setFill];UIRectFill(R(1.5,1.5+j*.5,26,.5));
 }
 const float y[]={10.5,18,13.5};
 for(int i=0;i<3;i++){
  float x=6.5+8*i,k=y[i];
  mixerPart(R(x-1,6.5,2,19),1,chromeColor(.43,.47,.53,1));
  mixerPart(R(x-1,6,2,19),1,black);
  for(int j=0;j<9;j++){
   float w=j%4?.75f:1.5f;
   [chromeColor(.69,.72,.76,1)setFill];
   UIRectFill(R(x-2-w,7+j*2,w,.5));UIRectFill(R(x+2,7+j*2,w,.5));
  }
  mixerPart(R(x-3.5,k-2,7,7),1.5,chromeColor(0,0,0,.6));
  mixerPart(R(x-3.5,k-3,7,7),1.5,black);
  mixerPart(R(x-3,k-2.5,6,5.5),1,chromeColor(.53,.57,.63,1));
  mixerPart(R(x-3,k-2.5,6,4.5),1,silver);
  [chromeColor(1,1,1,1)setFill];UIRectFill(R(x-2.5,k-2.5,5,.5));
  [black setFill];UIRectFill(R(x-3,k-.5,6,1));
  mixerPart(R(x-2.5,2.5,5,3),1,black);
  mixerPart(R(x-2,3,4,2),.5,chromeColor(1,.48,.02,1));
  [chromeColor(1,.88,.37,1)setFill];UIRectFill(R(x-1.5,3,3,1));
 }
 icon=[UIGraphicsGetImageFromCurrentImageContext() retain];UIGraphicsEndImageContext();
 return icon;
}
