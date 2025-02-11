b15 : edit_box
{
    edit_width = 50;
    edit_limit = 1024;
    fixed_width = false;
    alignment = centered;
    horizontal_margin = none;
    vertical_margin = none;
}
b30 : edit_box
{
    edit_width = 100;
    edit_limit = 1024;
    fixed_width = false;
    alignment = centered;
    horizontal_margin = none;
    vertical_margin = none;
}
tog : toggle
{
    vertical_margin = none;
    horizontal_margin = 0.2;
}
rwo : row
{
    fixed_width = true;
    alignment = left;
}
rrw : radio_row
{
    fixed_width = true;
    alignment = left;
}
dia : dialog
{
    key = "dcl";
    spacer_1;
    : boxed_column
    {
        label = "Output";
        : rrw
        {
            : radio_button { key = "tab"; label = "Table"; }
            : radio_button { key = "txt"; label = "Text File"; }
            : radio_button { key = "csv"; label = "CSV File"; }
            : radio_button { key = "com"; label = "Command line"; }
        }
        spacer;
    }
    : boxed_column
    {
        label = "Headings";
        spacer_1;
        : rwo
        {
            : tog { key = "tg1"; }
            : b30 { key = "ed1"; }
            : spacer
            {
                fixed_width = false;
                vertical_margin = 2.5;
                width = 20;
            }
        }
        : rwo
        {
            spacer;
            : tog { key = "tg2"; }
            : b15 { key = "ed2"; }
            : b15 { key = "ed3"; }
            : b15 { key = "ed4"; }
            : tog { key = "tg3"; }
            spacer;
        }
        spacer_1;
    }
    : row
    {
        : boxed_column
        {
            label = "Sort By";
            : rrw
            {
                : radio_button { key = "blk"; label = "Block"; }
                : radio_button { key = "qty"; label = "Quantity"; }
            }
            spacer;
        }
        : boxed_column
        {
            label = "Sort Order";
            : rrw
            {
                : radio_button { key = "asc"; label = "Ascending"; }
                : radio_button { key = "des"; label = "Descending"; }
            }
            spacer;
        }
    }
    spacer_1; ok_cancel;
}
