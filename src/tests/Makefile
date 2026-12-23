
all:

.PHONY: check abstract-config config-identity config-reservation firewall-config guest-id guest-identity hookscript storage-tunnel vnet-access
check: abstract-config config-identity config-reservation firewall-config guest-id guest-identity hookscript storage-tunnel vnet-access

abstract-config: abstract-config-tests.pl
	perl -I.. ./abstract-config-tests.pl

config-identity: config-identity-tests.pl
	perl -I.. ./config-identity-tests.pl

config-reservation: config-reservation-tests.pl
	perl -I.. ./config-reservation-tests.pl

firewall-config: firewall-config-tests.pl
	perl -I.. ./firewall-config-tests.pl

guest-id: guest-id-tests.pl
	perl -I.. ./guest-id-tests.pl

guest-identity: guest-identity-tests.pl
	perl -I.. ./guest-identity-tests.pl

hookscript: hookscript-tests.pl
	perl -I.. ./hookscript-tests.pl

storage-tunnel: storage-tunnel-tests.pl
	perl -I.. ./storage-tunnel-tests.pl

vnet-access: vnet-access-tests.pl
	perl -I.. ./vnet-access-tests.pl
