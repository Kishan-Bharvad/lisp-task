t_connect_dialog : dialog {
    label = "T-Connect Options";
    : column {
        : row {
            : text {
                label = "Select Layer:";
            }
            : popup_list {
                key = "layer_list";
                width = 30;
            }
        }
        : row {
            : text {
                label = "Second Block Selection:";
            }
            : radio_button {
                label = "From Dropdown";
                key = "second_block_dropdown";
                value = "1";
            }
            : radio_button {
                label = "From Drawing";
                key = "second_block_drawing";
                value = "0";
            }
        }
        : row {
            : text {
                label = "Select Sprinkler Block:";
            }
            : popup_list {
                key = "sprinkler_list";
                width = 30;
            }
        }
        
        : row {
            : button {
                label = "Multiple Columns";
                key = "multiple_columns";
            }
            : button {
                label = "Single Column";
                key = "single_column";
            }
            : button {
                label = "Column Wise";
                key = "column_wise";
            }
        }
        : row {
            : button {
                label = "Cancel";
                key = "cancel";
                is_cancel = true;
            }
        }
    }
}