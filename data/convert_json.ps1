#
function uniqueId {
    $g = [guid]::NewGuid()
    $v = [string]$g
    $v = $v.Replace("-", "")
    $v = $v.substring(0,20)
    return $v
}

#
$data = Get-Content -Raw -Path ".\daily-readings.json" | ConvertFrom-Json

$Obj = @{}
$orderedByDate = [ordered]@{}

$data | Group-Object -Property Date | ForEach-Object {
  $first = $_.Name;

  $dateGroup   = $_.Group | Select-object -Property * -ExcludeProperty Date;

  $orderedByDate[$first]  = $dateGroup
}


$xxx = [ordered]@{}
foreach ($h in $orderedByDate.GetEnumerator() )
{
  $orderedByTime = [ordered]@{}
  $h.Value | Group-Object -Property Time | ForEach-Object {
      $first = $_.Name;

      $dateGroup = $_.Group | Select-object -Property * -ExcludeProperty Time;

      $fire = [ordered]@{};
      $dateGroup |% {
            $key = $(uniqueId)

            $fire[$key] = $_
        }
        $orderedByTime[$first] = $fire
        
    }
    $xxx[$h.Name]= $orderedByTime
}


$r1 = $xxx | ConvertTo-Json -Depth 50 

$encodingFixes = ([regex]'(?i)\\u([0-9a-h]{4})').Replace($r1, {
    param($Match) "$([char][int64]"0x$($Match.Groups[1].Value)")"
    })


 "{`n`"readings`":" + $encodingFixes + "`n}" | Out-file ".\dateGroupedReadings.json" -Encoding Default



