typedef long ssize_t;
typedef unsigned long size_t;
typedef long off_t;
typedef unsigned int gid_t;
struct _IO_FILE;
struct in6_addr { unsigned char s6_addr[16]; };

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

const struct in6_addr in6addr_any = {{{0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0}}};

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

int getifaddrs(void** l) { if(l) *l=0; return 0; }
void freeifaddrs(void* l) {}

int memfd_create(const char* n, unsigned int f) { return -1; }

static char gmu[48]; static int mu_init=0;
static void ensure(void) { if(!mu_init){ pthread_mutex_init(gmu,0); mu_init=1; } }
int pthread_spin_init(void* l, int ps) { ensure(); return 0; }
int pthread_spin_destroy(void* l) { return 0; }
int pthread_spin_lock(void* l) { ensure(); return pthread_mutex_lock(gmu); }
int pthread_spin_unlock(void* l) { ensure(); return pthread_mutex_unlock(gmu); }
