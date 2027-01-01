#include "AWAddress.h"
#include <arpa/inet.h>
#include <assert.h>
static int allowed(const char *ip) {
    struct sockaddr_in s = {0};
    s.sin_family = AF_INET;
    assert(inet_pton(AF_INET,ip,&s.sin_addr)==1);
    return AWPublicAddress((struct sockaddr *)&s);
}
int main(void) {
    const char *blocked[] = {"127.0.0.1","127.2.3.4","0.0.0.0","192.168.0.1","192.168.255.255",
        "10.0.0.1","172.16.0.1","172.31.255.255","169.254.1.2","100.64.0.1","224.0.0.1",
        "192.0.2.10","198.18.0.1","203.0.113.1","255.255.255.255"};
    for (unsigned i=0; i<sizeof(blocked)/sizeof(*blocked); i++) assert(!allowed(blocked[i]));
    assert(allowed("172.32.0.1") && allowed("1.1.1.1") && allowed("8.8.8.8"));
    struct sockaddr_in6 v6 = {0};
    v6.sin6_family = AF_INET6;
    assert(!AWPublicAddress((struct sockaddr *)&v6));
    return 0;
}
