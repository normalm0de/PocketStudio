// Draw a 29-point enamel tile with an inset pictogram.
static void disc(float x,float y,float d,id c){
 [c setFill];[[C(UIBezierPath)bezierPathWithOvalInRect:R(x,y,d,d)]fill];
}
static id tile(int n){
 static const float colors[][3]={{.35,.44,.58},{.85,.41,.03},{.13,.51,.81},{.24,.29,.4},{.52,.29,.68},{.13,.45,.66},{.12,.57,.64},{.19,.63,.17},{.25,.37,.67}};
 const float *p=colors[n];
 UIGraphicsBeginImageContextWithOptions((Point){29,29},0,2);
 id dark=chromeColor(.07,.11,.17,1),white=chromeColor(1,1,1,1);
 mixerPart(R(0,0,29,29),6,dark);
 mixerPart(R(.5,.5,28,28),5.5,chromeColor(.89,.93,.98,1));
 [[C(UIBezierPath)bezierPathWithRoundedRect:R(1,1,27,27) cornerRadius:5]addClip];
 for(int i=0;i<54;i++){
  float k=1.12f-i*.008f;
  [chromeColor(p[0]*k,p[1]*k,p[2]*k,1)setFill];UIRectFill(R(1,1+i*.5,27,.5));
 }
 switch(n){
 case 0:
  mixerPart(R(5,9,19,13),2,white);mixerPart(R(10,7,8,4),1,white);
  disc(9.5,10.5,10,dark);disc(11,12,7,chromeColor(.14,.35,.56,1));disc(12,13,2,white);break;
 case 1:{
  id path=[C(UIBezierPath)bezierPath];[path moveToPoint:(Point){17,4}];
  Point points[]={{7,16},{13,16},{11,25},{22,12},{16,12},{17,4}};
  for(int i=0;i<6;i++)[path addLineToPoint:points[i]];
  [white setFill];[path fill];break;}
 case 2:
  mixerPart(R(5,6,19,17),1.5,white);mixerPart(R(7,8,15,13),.5,chromeColor(.22,.65,.88,1));
  disc(16,9,4,chromeColor(1,.82,.13,1));disc(7,13,8,chromeColor(.2,.59,.21,1));mixerPart(R(7,17,15,4),0,chromeColor(.2,.59,.21,1));break;
 case 3:
  for(int j=0;j<2;j++)for(int i=0;i<2;i++)mixerPart(R(6+9*i,6+9*j,8,8),2,white);break;
 case 4:
  disc(12.5,5,4,white);disc(8,7,13,white);mixerPart(R(6,17,17,3),1.5,white);disc(12.5,21,4,white);break;
 case 5:
  disc(8,5,13,white);disc(11,8,7,dark);mixerPart(R(6,12,17,12),2,white);disc(12.5,15,4,dark);mixerPart(R(13.5,18,2,3),1,dark);break;
 case 6:
  for(int i=0;i<5;i++)mixerPart(R(5+i*4,19-3*i,3,3+3*i),.5,white);break;
 case 7:
  mixerPart(R(4,9,20,11),2,white);mixerPart(R(24,12,2,5),1,white);mixerPart(R(6,11,16,7),1,dark);
  for(int i=0;i<3;i++)mixerPart(R(7+5*i,12,4,5),.5,chromeColor(.46,.94,.16,1));break;
 case 8:
  for(int i=0;i<3;i++){mixerPart(R(5,6+6*i,19,5),1.5,white);disc(19,7+6*i,3,dark);}break;
 }
 disc(-8,-30,45,chromeColor(1,1,1,.18));
 id result=UIGraphicsGetImageFromCurrentImageContext();UIGraphicsEndImageContext();return result;
}
