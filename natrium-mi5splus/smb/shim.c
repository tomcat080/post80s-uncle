/* bionic 缺口 shim v3：getifaddrs 经 SIOCGIFCONF/SIOCGIFADDR 真实枚举网卡 */
#include <sys/ioctl.h>
#include <sys/socket.h>
#include <net/if.h>
#include <netinet/in.h>
#include <ifaddrs.h>
#include <string.h>
#include <stdlib.h>
#include <unistd.h>

struct _IO_FILE;

extern ssize_t write(int, const void*, size_t);
extern ssize_t read(int, void*, size_t);
extern ssize_t pwrite(int, const void*, size_t, off_t);
extern size_t fwrite(const void*, size_t, size_t, struct _IO_FILE*);
extern int open(const char*, int, int);
extern int close(int);
extern int pthread_mutex_init(void*, const void*);
extern int pthread_mutex_lock(void*);
extern int pthread_mutex_unlock(void*);
extern int pthread_mutex_destroy(void*);

const struct in6_addr in6addr_any = {{0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0}};

ssize_t __write_chk(int fd, const void* buf, size_t count, size_t bl) { return write(fd,buf,count); }
ssize_t __pwrite_chk(int fd, const void* buf, size_t count, off_t off, size_t bl) { return pwrite(fd,buf,count,off); }
size_t __fwrite_chk(const void* p, size_t size, size_t n, struct _IO_FILE* f, size_t bl) { return fwrite(p,size,n,f); }

char* strchrnul(const char* s, int c) { while(*s && *s!=c) s++; return (char*)s; }

int getentropy(void* buf, size_t len) {
  int fd=open("/dev/urandom",0,0);
  if(fd<0) return -1;
  char* p=(char*)buf; size_t n=len;
  while(n){ ssize_t r=read(fd,p,n); if(r<=0){close(fd);return -1;} p+=r; n-=r; }
  close(fd); return 0;
}

int getgrgid_r(gid_t g, void* gr, char* buf, size_t len, void** res) { if(res) *res=0; return -1; }
int getgrnam_r(const char* n, void* gr, char* buf, size_t len, void** res) { if(res) *res=0; return -1; }

static char* dstrdup(const char* s) {
  size_t n=strlen(s)+1; char* p=(char*)malloc(n); if(p) memcpy(p,s,n); return p;
}

int getifaddrs(struct ifaddrs **lp) {
  if(!lp) return -1;
  *lp = NULL;
  int s = socket(AF_INET, SOCK_DGRAM, 0);
  if(s<0) return -1;
  char buf[4096];
  struct ifconf ifc;
  memset(&ifc,0,sizeof(ifc));
  ifc.ifc_len = (int)sizeof(buf);
  ifc.ifc_buf = buf;
  if(ioctl(s, SIOCGIFCONF, &ifc)<0){ close(s); return -1; }
  int cnt = ifc.ifc_len / (int)sizeof(struct ifreq);
  struct ifaddrs *head=NULL, *tail=NULL;
  for(int i=0;i<cnt;i++){
    struct ifreq *r=&((struct ifreq*)buf)[i];
    char name[IFNAMSIZ];
    memcpy(name, r->ifr_name, IFNAMSIZ);
    name[IFNAMSIZ-1]=0;
    struct ifreq aq;
    memset(&aq,0,sizeof(aq));
    memcpy(aq.ifr_name, name, IFNAMSIZ);
    if(ioctl(s, SIOCGIFADDR, &aq)<0) continue;
    if(aq.ifr_addr.sa_family != AF_INET) continue;
    struct ifaddrs *a=(struct ifaddrs*)calloc(1,sizeof(*a));
    if(!a) break;
    a->ifa_name = dstrdup(name);
    struct ifreq flq;
    memset(&flq,0,sizeof(flq));
    memcpy(flq.ifr_name, name, IFNAMSIZ);
    if(ioctl(s, SIOCGIFFLAGS, &flq)==0) a->ifa_flags = flq.ifr_flags;
    struct sockaddr_in *ai=(struct sockaddr_in*)calloc(1,sizeof(*ai));
    memcpy(ai, &aq.ifr_addr, sizeof(*ai));
    a->ifa_addr=(struct sockaddr*)ai;
    struct ifreq mq;
    memset(&mq,0,sizeof(mq));
    memcpy(mq.ifr_name, name, IFNAMSIZ);
    struct sockaddr_in *nm=(struct sockaddr_in*)calloc(1,sizeof(*nm));
    if(ioctl(s, SIOCGIFNETMASK, &mq)==0) memcpy(nm, &mq.ifr_netmask, sizeof(*nm));
    a->ifa_netmask=(struct sockaddr*)nm;
    a->ifa_dstaddr=NULL; a->ifa_data=NULL;
    if(tail) tail->ifa_next=a; else head=a;
    tail=a;
  }
  close(s);
  *lp=head;
  return 0;
}

void freeifaddrs(struct ifaddrs *lp) {
  while(lp){
    struct ifaddrs *n=lp->ifa_next;
    free(lp->ifa_name); free(lp->ifa_addr); free(lp->ifa_netmask); free(lp);
    lp=n;
  }
}

int memfd_create(const char* n, unsigned int f) { return -1; }

static char gmu[48]; static int mu_init=0;
static void ensure(void) { if(!mu_init){ pthread_mutex_init(gmu,0); mu_init=1; } }
int pthread_spin_init(void* l, int ps) { ensure(); return 0; }
int pthread_spin_destroy(void* l) { return 0; }
int pthread_spin_lock(void* l) { ensure(); return pthread_mutex_lock(gmu); }
int pthread_spin_unlock(void* l) { ensure(); return pthread_mutex_unlock(gmu); }
