pageextension 50100 "Sales Line Free Stock (Loc)" extends "Sales Order Subform"
{
    layout
    {
        addafter("No.")
        {
            field(FreeStockLoc; FreeStockLoc)
            {
                ApplicationArea = All;
                Caption = 'Free Stock (Loc.)';
                ToolTip = ‘Specifies the inventory minus the quantity on sales orders for this item at the selected location.’;
                Editable = false;
            }
            field(FreeStockLocExclLine; FreeStockLocExclLine)
            {
                ApplicationArea = All;
                Caption = 'Free Stock Excl. Line (Loc.)';
                ToolTip = ‘Specifies the available stock at the selected location, excluding the outstanding quantity on this line.’;
                Editable = false;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        UpdateFreeStockLoc();
    end;

    trigger OnAfterGetCurrRecord()
    begin
        UpdateFreeStockLoc();
    end;

    modify("No.")
    {
        trigger OnAfterValidate()
        begin
            UpdateFreeStockLoc();
            CurrPage.Update(false);
        end;
    }
    modify("Location Code")
    {
        trigger OnAfterValidate()
        begin
            UpdateFreeStockLoc();
            CurrPage.Update(false);
        end;
    }
    modify(Quantity)
    {
        trigger OnAfterValidate()
        begin
            UpdateFreeStockLoc();
            CurrPage.Update(false);
        end;
    }

    var
        FreeStockLoc: Decimal;
        FreeStockLocExclLine: Decimal;
        ItemRec: Record Item;

    local procedure UpdateFreeStockLoc()
    var
        QtyOnSO_Base: Decimal;
        Outst_Base: Decimal;
    begin
        FreeStockLoc := 0;
        FreeStockLocExclLine := 0;

        if (Type <> Type::Item) or ("No." = '') then
            exit;

        if not ItemRec.Get("No.") then
            exit;

        if "Location Code" <> ‘’ then
            ItemRec.SetRange("Location Filter", "Location Code")
        else
            ItemRec.SetRange("Location Filter");

        ItemRec.CalcFields(Inventory, "Qty. on Sales Order");

        QtyOnSO_Base := ItemRec."Qty. on Sales Order";
        FreeStockLoc := ItemRec.Inventory - QtyOnSO_Base;

        // Subtract this line’s own outstanding qty to avoid double-counting it against free stock
        Outst_Base := "Outstanding Qty. (Base)";
        FreeStockLocExclLine := ItemRec.Inventory - (QtyOnSO_Base - Outst_Base);
    end;
}