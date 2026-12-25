// Read the power source when the panel opens. No polling or registry writes.
extern id IOServiceMatching(const char*);
extern unsigned IOServiceGetMatchingService(unsigned,id);
extern id IORegistryEntryCreateCFProperty(unsigned,id,id,unsigned);
extern int IOObjectRelease(unsigned);
static id gauge(void){
 unsigned port=IOServiceGetMatchingService(0,IOServiceMatching("AppleD1881PMUPowerSource"));
 if(!port)return @"Battery details unavailable";
 id keys[]={@"CurrentCapacity",@"MaxCapacity",@"DesignCapacity",@"CycleCount",@"Temperature",@"Voltage"};
 double v[6]={0};BOOL ok=1;
 for(int i=0;i<6;i++){
  id x=IORegistryEntryCreateCFProperty(port,keys[i],0,0);
  if(x){v[i]=[x doubleValue];CFRelease(x);}else ok=0;
 }
 IOObjectRelease(port);
 if(!ok)return @"Battery details unavailable";
 return F(@"%.0f / %.0f mAh    ·    %.0f cycle%@\n%.2f V  ·  %.1f °C  ·  Rated %.0f mAh",v[0],v[1],v[3],v[3]==1?@"":@"s",v[5]/1000,v[4]/100,v[2]);
}
