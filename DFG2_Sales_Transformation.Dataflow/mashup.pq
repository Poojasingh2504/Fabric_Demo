[StagingDefinition = [Kind = "FastCopy"]]
section Section1;
shared #"Sales_Input xlsx" = let
  Source = Lakehouse.Contents([HierarchicalNavigation = null, EnableVorder = true, OutputMetadataRefresh = true]),
  #"Navigation 1" = Source{[workspaceId = "1c5bd8c4-f23d-4292-9fe4-aee1a24b1f74"]}[Data],
  #"Navigation 2" = #"Navigation 1"{[lakehouseId = "898ba3c9-18f9-4fa4-b359-4140cc5a9ed5"]}[Data],
  #"Navigation 3" = #"Navigation 2"{[Id = "Files", ItemKind = "Folder"]}[Data],
  #"Navigation 4" = #"Navigation 3"{[Name = "Input"]}[Content],
  #"Navigation 5" = #"Navigation 4"{[Name = "Sales_Input.xlsx"]}[Content],
  #"Imported Excel workbook" = Excel.Workbook(#"Navigation 5", null, true),
  Navigation = #"Imported Excel workbook"{[Item = "Sales", Kind = "Sheet"]}[Data],
  #"Promoted headers" = Table.PromoteHeaders(Navigation, [PromoteAllScalars = true]),
  #"Changed column type" = Table.TransformColumnTypes(#"Promoted headers", {{"OrderID", Int64.Type}, {"Customer", type text}, {"Region", type text}, {"Product", type text}, {"Quantity", Int64.Type}, {"UnitPrice", Int64.Type}, {"Discount", Int64.Type}, {"Status", type text}}),
  #"Removed columns" = Table.RemoveColumns(#"Changed column type", {"Customer"}),
  #"Filtered rows" = Table.SelectRows(#"Removed columns", each ([Status] = "Completed")),
  #"Added custom" = Table.AddColumn(#"Filtered rows", "NetSales", each ([Quantity] * [UnitPrice]) - [Discount]),
  #"Changed column type 1" = Table.TransformColumnTypes(#"Added custom", {{"UnitPrice", type number}, {"Discount", type number}, {"NetSales", type number}}),
  #"Grouped rows" = Table.Group(#"Changed column type 1", {"Region"}, {{"TotalQuantity", each List.Sum([Quantity]), type nullable number}, {"TotalNetSales", each List.Sum([NetSales]), type nullable number}})
in
  #"Grouped rows";
