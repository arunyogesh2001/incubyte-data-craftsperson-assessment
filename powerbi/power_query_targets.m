// Targets workbook via Power Query: unpivot months, lakhs->INR, apply Revisions sheet Q4 US, rename UK/USA
let
  Source = Excel.Workbook(File.Contents("targets_FY26.xlsx"), null, true),
  Sheet = Source{[Item="FY26 Targets",Kind="Sheet"]}[Data],
  Promoted = Table.PromoteHeaders(Table.Skip(Sheet,4)),
  Unpivoted = Table.UnpivotOtherColumns(Promoted, {"Region"}, "Month", "TargetLakhs"),
  Typed = Table.TransformColumnTypes(Unpivoted, {{"TargetLakhs", type number}}),
  Inr = Table.AddColumn(Typed, "target_inr", each [TargetLakhs]*100000),
  Region = Table.TransformColumns(Inr, {{"Region", each if _="United Kingdom" then "UK" else if _="USA" then "US" else _, type text}})
  // Then merge Revisions sheet on Region+Month and replace target_inr where Revised present (US Jan-Mar 2026).
in Region
