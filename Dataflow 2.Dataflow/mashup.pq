[StagingDefinition = [Kind = "FastCopy"]]
section Section1;
[DataDestinations = {[Definition = [Kind = "Reference", QueryName = "Sales_Input xlsx_DataDestination", IsNewTarget = true], Settings = [Kind = "Automatic", TypeSettings = [Kind = "File", TransformationQueryName = "Sales_Input xlsx_DataDestinationTransform"]]]}]
shared #"Sales_Input xlsx" = let
    Source = Lakehouse.Contents([HierarchicalNavigation = null, EnableVorder = true, OutputMetadataRefresh = true]),
    #"Navigation 1" = Source{[workspaceId = "1c5bd8c4-f23d-4292-9fe4-aee1a24b1f74"]}[Data],
    #"Navigation 2" = #"Navigation 1"{[lakehouseId = "898ba3c9-18f9-4fa4-b359-4140cc5a9ed5"]}[Data],
    #"Navigation 3" = #"Navigation 2"{[Id = "Files", ItemKind = "Folder"]}[Data],
    #"Navigation 4" = #"Navigation 3"{[Name = "Input"]}[Content],
    #"Navigation 5" = #"Navigation 4"{[Name = "Sales_Input.xlsx"]}[Content],
    #"Imported Excel workbook" = Excel.Workbook(#"Navigation 5", null, true),
    #"Navigation 6" = #"Imported Excel workbook"{[Item = "Sales", Kind = "Sheet"]}[Data],
    #"PromotedHeaders" = Table.PromoteHeaders(#"Navigation 6", [PromoteAllScalars = true]),
    #"Step 1 - group_values" = Table.ReplaceValue(#"PromotedHeaders", 500, null, Replacer.ReplaceValue, {"Discount"}),
    #"Step 2 - add_column" = Table.AddColumn(#"Step 1 - group_values", "Discount_Status", each if [Discount] = null then "Missing" else "Available"),
    #"Step 3 - add_column" = Table.AddColumn(#"Step 2 - add_column", "Discount_Clean", each if [Discount] = null then 0 else [Discount]),
    #"Step 4 - add_column" = Table.AddColumn(#"Step 3 - add_column", "Order_Category", each if [Quantity] >= 3 then "Bulk" else "Regular"),
    #"Step 5 - add_column" = Table.AddColumn(#"Step 4 - add_column", "Customer_Standardized", each Text.Upper(Text.Trim([Customer]))),
    #"Step 6 - change_column_type" = Table.TransformColumnTypes(#"Step 5 - add_column", {{"OrderID", type text}}),
    #"Step 7 - change_column_type" = Table.TransformColumnTypes(#"Step 6 - change_column_type", {{"UnitPrice", type number}}),
    #"Step 8 - change_column_type" = Table.TransformColumnTypes(#"Step 7 - change_column_type", {{"Discount", type number}}),
    #"Step 9 - change_column_type" = Table.TransformColumnTypes(#"Step 8 - change_column_type", {{"Discount_Clean", type number}}),
    #"Step 10 - remove_columns" = Table.RemoveColumns(#"Step 9 - change_column_type", {"Customer"}),
    #"Step 11 - filter_rows" = Table.SelectRows(#"Step 10 - remove_columns", each List.Contains({"Completed"}, [Status])),
    #"Step 12 - add_column" = Table.AddColumn(#"Step 11 - filter_rows", "NetSales", each ([Quantity] * [UnitPrice]) - [Discount]),
    #"Step 13 - aggregate" = Table.Group(#"Step 12 - add_column", {"Region"}, {{"Quantity", each List.Sum([Quantity]), type nullable number}, {"NetSales", each List.Sum([NetSales]), type nullable number}}),
    #"Step 14 - rename_column" = Table.RenameColumns(#"Step 13 - aggregate", {{"Quantity", "TotalQuantity"}}),
    #"Step 15 - rename_column" = Table.RenameColumns(#"Step 14 - rename_column", {{"NetSales", "TotalNetSales"}})
in
    #"Step 15 - rename_column";
shared #"Sales_Input xlsx_DataDestination" = let
  Pattern = Lakehouse.Contents([HierarchicalNavigation = true, EnableVorder = true, OutputMetadataRefresh = true, CreateNavigationProperties = false, EnableFolding = false]),
  Navigation_1 = Pattern{[workspaceId = "1c5bd8c4-f23d-4292-9fe4-aee1a24b1f74"]}[Data],
  Navigation_2 = Navigation_1{[lakehouseId = "898ba3c9-18f9-4fa4-b359-4140cc5a9ed5"]}[Data],
  Navigation_3 = Navigation_2{[Id = "Files", ItemKind = "Folder"]}[Data],
  Navigation_4 = Navigation_3{[Name = "Output"]}[Content],
  FileNavigation = Navigation_4{[Name = "Fabric_Output.csv"]}?[Content]?
in
  FileNavigation;
shared #"Sales_Input xlsx_DataDestinationTransform" = Csv.OutputConfiguration([Encoding = 65001, Delimiter = ","]);
