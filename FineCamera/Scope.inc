// Opt-in secondary preview. Do not replace Camera's own output or delegate.
- (void)stopScope {
 id out=output;output=0;
 if(out){
  [out setSampleBufferDelegate:0 queue:0];
  @try{if([[session outputs]containsObject:out])[session removeOutput:out];}@catch(id ex){}
  [out release];[session release];session=0;
 }
 [scope setImage:0];[scope setHidden:1];scopeMode=0;
}
- (void)scopeMode:(int)n {
 if(scopeMode==n){[self stopScope];return;}
 if(eco){[hud setText:@"Turn Power saver off for scopes"];return;}
 if(!output){
  id s=[ctl currentSession],o=[[C(AVCaptureVideoDataOutput)new]autorelease];
  if(!o||![s canAddOutput:o]){[hud setText:@"Preview feed unavailable"];return;}
  [o setAlwaysDiscardsLateVideoFrames:1];
  [o setVideoSettings:[C(NSDictionary)dictionaryWithObject:[C(NSNumber)numberWithInt:0x42475241] forKey:kCVPixelBufferPixelFormatTypeKey]];
  session=[s retain];output=[o retain];
  @try{[o setSampleBufferDelegate:self queue:&_dispatch_main_q];[s addOutput:o];}
  @catch(id ex){[self stopScope];[hud setText:@"Feed unsupported"];return;}
 }
 scopeMode=n;lastFrame=0;[scope setHidden:0];
}
- (void)captureOutput:(id)out didOutputSampleBuffer:(void*)sample fromConnection:(id)connection {
 double now=CFAbsoluteTimeGetCurrent();
 if(out!=output || !scopeMode || now-lastFrame<.20 || !available(host) || [host hasInFlightCaptures])return;
 lastFrame=now;
 void *pb=CMSampleBufferGetImageBuffer(sample);
 if(!pb || CVPixelBufferGetPixelFormatType(pb)!=0x42475241 || CVPixelBufferLockBaseAddress(pb,1))return;
 @try {
 unsigned w=CVPixelBufferGetWidth(pb),h=CVPixelBufferGetHeight(pb),stride=CVPixelBufferGetBytesPerRow(pb);
 unsigned char *src=CVPixelBufferGetBaseAddress(pb);
 if(!src||w<160||h<160)return;
 UIGraphicsBeginImageContextWithOptions((Point){120,160},0,1);
 void *ctx=UIGraphicsGetCurrentContext();
 unsigned char *dst=CGBitmapContextGetData(ctx);unsigned pitch=CGBitmapContextGetBytesPerRow(ctx);
 if(!dst||pitch<480){UIGraphicsEndImageContext();return;}
 int bins[60]={0},previous[120]={0},peak=1;
 for(int y=0;y<160;y++){
  int left=0;
  for(int x=0;x<120;x++){
   int u=w>h?y:x,v=w>h?119-x:y;
   int sx=u*w/(w>h?160:120),sy=v*h/(w>h?120:160);
   if(scopeMode==4){sx=w/2+((int)sx-(int)w/2)/4;sy=h/2+((int)sy-(int)h/2)/4;}
   unsigned char *p=src+sy*stride+4*sx,*q=dst+y*pitch+4*x;
   int l=(p[0]*29+p[1]*150+p[2]*77)>>8,dx=l-left,dy=l-previous[x];
   previous[x]=left=l;
   if(scopeMode==1){int count=++bins[l*60/256];if(count>peak)peak=count;}
   q[0]=q[1]=q[2]=l;q[3]=255;
   if(scopeMode==2&&x&&y&&dx*dx+dy*dy>2200){q[1]=255;q[0]=q[2]=0;}
   if(scopeMode==3&&l>=245)q[0]=q[1]=q[2]=((x+y)&4)?0:255;
   if(scopeMode==4){q[0]=p[0];q[1]=p[1];q[2]=p[2];}
  }
 }
 if(scopeMode==1){
  [dark setFill];UIRectFill(R(0,111,120,49));[white setFill];
  for(int i=0;i<60;i++){int h=1+46*bins[i]/peak;UIRectFill(R(2*i,160-h,2,h));}
 }
 [scope setImage:UIGraphicsGetImageFromCurrentImageContext()];UIGraphicsEndImageContext();
 }@finally{CVPixelBufferUnlockBaseAddress(pb,1);}
}
