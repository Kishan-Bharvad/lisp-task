// t_connect_dialog : dialog {
//     label = "T-Connect Options";
    
//     : row {
//         : button {
//             label = "Multiple Column Selection";
//             key = "multiple_columns";
//             fixed_width = true;
//             alignment = centered;
//         }
//         : button {
//             label = "Single Row/Column";
//             key = "single_column";
//             fixed_width = true;
//             alignment = centered;
//         }
//         : button {
//             label = "Column-wise Connections";
//             key = "column_wise";
//             fixed_width = true;
//             alignment = centered;
//         }
//     }
    
//     ok_cancel;  // Move this below to ensure OK/Cancel buttons are at the bottom
// // }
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

// t_connect_dialog : dialog {
//   label = "T-Connect Options";
//   : popup_list {
//     key = "layer_list";
//     label = "Select Layer:";
//   }
//   : button {
//     key = "multiple_columns";
//     label = "Multiple Columns";
//   }
//   : button {
//     key = "single_column";
//     label = "Single Column";
//   }
//   : button {
//     key = "column_wise";
//     label = "Column-wise Connections";
//   }
//   : button {
//     key = "cancel";
//     label = "Cancel";
//   }
//   ok_cancel;
// }