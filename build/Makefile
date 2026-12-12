# ------------------------------------------------------------------------------
# Paths
# ------------------------------------------------------------------------------
PRJ_HOME     ?= $(abspath ../)
TB_HOME      ?= $(PRJ_HOME)/tb
RTL_HOME     ?= $(PRJ_HOME)/rtl
BUILD_HOME   ?= $(PRJ_HOME)/build

# Use 'CDNS-IEEE' instead of 'CDNS-1.2' UVM class library revision for
# the new features (i.e. `uvm_{object, component}_abstract_utils macro)
UVM_HOME     ?= CDNS-IEEE

export PRJ_HOME TB_HOME RTL_HOME

ifeq ($(strip $(PRJ_HOME)),)
  $(error PRJ_HOME is empty - provide the path to the project root directory)
endif

# ------------------------------------------------------------------------------
# Simulation parameters
# ------------------------------------------------------------------------------
USE_UVM        ?= 0
TEST           ?= change_uvm_test_name
VERBOSITY      ?= UVM_HIGH
MAX_QUIT_COUNT ?= 10
TIMEOUT_US     ?= 10000
TIMESTAMP_US   ?= 100
TIMEUNIT       ?= 1ns
TIMEPRECISION  ?= 1ps
DEBUG          ?= 0
COVERAGE       ?= 0
GUI            ?= 0
SEED           ?= random
SCRIPT_PATH    ?= probes.tcl
SOURCE_FILE	   ?= $(BUILD_HOME)/tb.f

export USE_UVM TEST VERBOSITY MAX_QUIT_COUNT TIMEOUT_US TIMESTAMP_US
export DEBUG COVERAGE GUI SEED SCRIPT_PATH

# ------------------------------------------------------------------------------
# Simulator commands
# ------------------------------------------------------------------------------
COMPILE_TOOL = xrun -elaborate
RUN_TOOL     = xrun

TOP_MODULE_NAME ?= tb_systolic_array_os
export TOP_MODULE_NAME

# ------------------------------------------------------------------------------
# Compile options
# ------------------------------------------------------------------------------
COMPILE_OPTS += -f $(SOURCE_FILE)
ifeq ($(USE_UVM), 1)
  COMPILE_OPTS += +$(TEST)
  COMPILE_OPTS += -uvm
  COMPILE_OPTS += -uvmhome $(UVM_HOME)
endif
COMPILE_OPTS += -sysv
COMPILE_OPTS += -sv
COMPILE_OPTS += -64bit
COMPILE_OPTS += -mccodegen
COMPILE_OPTS += -mcmaxcores $(shell nproc --ignore=2)
COMPILE_OPTS += -access +rwc
COMPILE_OPTS += -timescale $(TIMEUNIT)/$(TIMEPRECISION)
COMPILE_OPTS += -top $(TOP_MODULE_NAME)

ifeq ($(DEBUG), 1)
  COMPILE_OPTS += -linedebug -classlinedebug
  ifeq ($(USE_UVM), 1)
    COMPILE_OPTS += -uvmlinedebug
    RUN_OPTS += +UVM_RESOURCE_database_TRACE
  endif
else
  COMPILE_OPTS += -quiet -nocopyright
endif

ifeq ($(COVERAGE), 1)
  COMPILE_OPTS += -coverage all -cov_cgsample -covoverwrite
  COMPILE_OPTS += -covfile $(PRJ_HOME)/run/cov_cfg.ccf
endif

# ------------------------------------------------------------------------------
# Run options
# ------------------------------------------------------------------------------
RUN_OPTS += -64bit -R
RUN_OPTS += -errormax 10
RUN_OPTS += -l run.log
RUN_OPTS += +timeout_us=$(TIMEOUT_US)
RUN_OPTS += +timestamp_us=$(TIMESTAMP_US)
RUN_OPTS += -seed $(SEED)

ifeq ($(USE_UVM), 1)
  RUN_OPTS += +UVM_NO_RELNOTES
  RUN_OPTS += +UVM_TESTNAME=$(TEST)
  RUN_OPTS += +UVM_VERBOSITY=$(VERBOSITY)
  RUN_OPTS += +UVM_MAX_QUIT_COUNT=$(MAX_QUIT_COUNT)
  RUN_OPTS += +UVM_TIMEOUT=$(TIMEOUT_US),YES
endif

ifeq ($(COVERAGE), 1)
  RUN_OPTS += -covtest $(TEST)
  RUN_OPTS += +en_cov
endif

ifeq ($(GUI), 1)
  RUN_OPTS += -gui
endif

ifneq ($(strip $(SCRIPT_PATH)),)
  RUN_OPTS += -input $(SCRIPT_PATH)
endif

# ------------------------------------------------------------------------------
# Targets
# ------------------------------------------------------------------------------

.PHONY: help
help:
	@echo ''
	@echo 'Usage: make [TARGET] [VAR=VALUE ...]'
	@echo ''
	@echo 'Targets:'
	@echo '  all        Elaborate and run simulation'
	@echo '  compile    Elaborate design and testbench without running'
	@echo '  run        Run an already-elaborated simulation'
	@echo '  clean_db   Remove simulator database (xcelium.d, waves, keys)'
	@echo '  clean_log  Remove log files'
	@echo '  clean_cov  Remove coverage working directory'
	@echo '  clean_all  Remove all generated artifacts'
	@echo '  help       Show this message'
	@echo ''
	@echo 'Variables:'
	@printf '  %-18s %-52s %s\n' 'Variable'        'Description'                                          'Default'
	@printf '  %-18s %-52s %s\n' '----------------' '----------------------------------------------------' '-----------'
	@printf '  %-18s %-52s %s\n' 'PRJ_HOME'        'Path to project root (auto-detected)'                 '../../'
	@printf '  %-18s %-52s %s\n' 'USE_UVM'         'Use UVM class library & simulator options'            '0'
	@printf '  %-18s %-52s %s\n' 'TEST'            'UVM test class name'                                  'change_uvm_test_name'
	@printf '  %-18s %-52s %s\n' 'VERBOSITY'       'UVM verbosity level'                                  'UVM_HIGH'
	@printf '  %-18s %-52s %s\n' 'MAX_QUIT_COUNT'  'UVM_ERROR count before fatal stop'                    '10'
	@printf '  %-18s %-52s %s\n' 'TIMEOUT_US'      'Simulation timeout in microseconds'                   '10000'
	@printf '  %-18s %-52s %s\n' 'TIMESTAMP_US'    'Progress log timestamp interval in microseconds'      '100'
	@printf '  %-18s %-52s %s\n' 'TIMEUNIT'        'Timescale time unit'                                  '1ns'
	@printf '  %-18s %-52s %s\n' 'TIMEPRECISION'   'Timescale time precision'                             '1ps'
	@printf '  %-18s %-52s %s\n' 'DEBUG'           'Enable line-level debug info: 0 or 1'                 '0'
	@printf '  %-18s %-52s %s\n' 'COVERAGE'        'Enable functional coverage collection: 0 or 1'        '0'
	@printf '  %-18s %-52s %s\n' 'GUI'             'Launch simulator GUI: 0 or 1'                         '0'
	@printf '  %-18s %-52s %s\n' 'SCRIPT_PATH'     'TCL probing script passed to simulator'               'probes.tcl'
	@printf '  %-18s %-52s %s\n' 'SEED'            'Simulation seed: integer or "random"'                 'random'
	@printf '  %-18s %-52s %s\n' 'SOURCE_FILE'     '`.f`-file with the list of RTL and TB source files'   '(BUILD_HOME)/tb.f'
	@echo ''

.PHONY: compile
compile:
	$(COMPILE_TOOL) $(COMPILE_OPTS)

.PHONY: run
run:
	$(RUN_TOOL) $(RUN_OPTS)

.PHONY: all
all: compile run

.PHONY: clean_db
clean_db:
	rm -rf ./xcelium.d ./waves.shm ./xrun.key ./xrun.history

.PHONY: clean_log
clean_log:
	rm -f ./*.log

.PHONY: clean_cov
clean_cov:
	rm -rf ./cov_work

.PHONY: clean_all
clean_all: clean_db clean_log clean_cov
