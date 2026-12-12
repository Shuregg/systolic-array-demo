database -open waves -shm -default
probe -create -shm -all -dynamic -depth all

if {[info exists ::env(MY_VAR)] && $::env(MY_VAR) eq "1"} {
    probe -create $uvm:{uvm_test_top} -shm -all -depth all
}

run
exit
