extern void *dlopen(const char*,int), *dlsym(void*,const char*);
extern int printf(const char*,...),atoi(const char*);
typedef unsigned long long U;
typedef struct {
 U virtualSize,resident,user,system,threadsUser,threadsSystem;
 int policy,faults,pageins,cow,msgSent,msgReceived,mach,unixCalls,csw,threads,running,priority;
} Task;
int main(int n,char **argv){
 int (*info)(int,int,U,void*,int)=dlsym((void*)-2,"proc_pidinfo");
 if(!info){printf("unsupported\n");return 1;}
 for(int i=1;i<n;i++){
  Task t={0};int pid=atoi(argv[i]);
  int sz=info(pid,4,0,&t,sizeof t);
  if(sz>0)printf("%d %llu %llu %d %d\n",pid,t.resident,t.user+t.system,t.csw,t.threads);
 }
 return 0;
}
