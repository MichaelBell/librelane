# Copyright 2026 LibreLane Contributors
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#      http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
source $::env(SCRIPTS_DIR)/openroad/common/io.tcl

read_db $::env(CURRENT_ODB)

set block [ord::get_db_block]

foreach lib $::env(_PNR_LIBS) {
    read_liberty $lib
}

foreach inst [$block getInsts] {
    set name [$inst getName]

    foreach replacement $::env(REPLACE_ECO_CELL) {
        set instance_pattern [dict get $replacement instance]
        set current_cell    [dict get $replacement current_cell]
        set new_cell        [dict get $replacement new_cell]

        if {[regexp -- $instance_pattern $name]} {
            set master [$inst getMaster]
            set master_name [$master getName]

            if {$master_name == $current_cell} {
                puts -nonewline "Replacing $name ($master_name) with $new_cell: "

                if { [replace_cell $name $new_cell] == 0 } {
                    puts "Failed"
                } else {
                    puts "OK"
                }
            }
        }
    }
}

write_db $::env(SAVE_ODB)
