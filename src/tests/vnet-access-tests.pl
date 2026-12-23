#!/usr/bin/perl

use v5.36;

use lib qw(..);

use Test::More;

my ($applied, $pending);

# the SDN stack is an optional dependency, so replace the parts that are used
BEGIN {
    $INC{'PVE/Network/SDN.pm'} = __FILE__;
}

package PVE::Network::SDN::Vnets {

    sub config($running = undef) {
        my $zones = $running ? $applied : $pending;
        return {
            ids => { map { $_ => { type => 'vnet', zone => $zones->{$_} } } keys $zones->%* } };
    }

    sub sdn_vnets_config($cfg, $id, $noerr = undef) {
        return $cfg->{ids}->{$id};
    }
}

# records the checked paths and allows all of them
package PVE::TestRPCEnv {
    sub new($class) { return bless { paths => [] }, $class; }

    sub check($self, $user, $path, $privs, $noerr = undef) {
        die "unexpected privileges\n" if "$privs->@*" ne 'SDN.Use';
        push $self->{paths}->@*, $path =~ s|^/sdn/zones/||r;
        return 1;
    }
}

package main;

use PVE::GuestHelpers;

my $tests = [
    {
        name => 'host bridge',
        expect => ['localnetwork/vnet0'],
    },
    {
        name => 'applied VNet',
        applied => 'zone1',
        pending => 'zone1',
        expect => ['zone1/vnet0'],
    },
    {
        name => 'new VNet, possibly named like a host bridge',
        pending => 'zone1',
        expect => ['localnetwork/vnet0', 'zone1/vnet0'],
    },
    {
        name => 'new VNet with tag',
        pending => 'zone1',
        tag => 5,
        expect => ['localnetwork/vnet0/5', 'zone1/vnet0/5'],
    },
    {
        name => 'VNet with pending zone change',
        applied => 'zone1',
        pending => 'zone2',
        expect => ['zone1/vnet0', 'zone2/vnet0'],
    },
    {
        name => 'VNet with pending removal',
        applied => 'zone1',
        expect => ['localnetwork/vnet0', 'zone1/vnet0'],
    },
    {
        name => 'trunks with tag',
        tag => 5,
        trunks => '10;20-21',
        expect => [map { "localnetwork/vnet0/$_" } (10, 20, 21, 5)],
    },
    {
        name => 'trunks without tag use tag 1 as PVID',
        trunks => '10;20',
        expect => [map { "localnetwork/vnet0/$_" } (10, 20, 1)],
    },
];

for my $test ($tests->@*) {
    $applied = $test->{applied} ? { vnet0 => $test->{applied} } : {};
    $pending = $test->{pending} ? { vnet0 => $test->{pending} } : {};

    my $rpcenv = PVE::TestRPCEnv->new();
    PVE::GuestHelpers::check_vnet_access(
        $rpcenv, 'user@pve', 'vnet0', $test->@{ 'tag', 'trunks' },
    );
    is_deeply($rpcenv->{paths}, $test->{expect}, $test->{name});
}

done_testing();
