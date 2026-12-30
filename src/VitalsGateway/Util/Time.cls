Class VitalsGateway.Util.Time
{

ClassMethod AddOffset(local As %String, timezone As %String) As %String [ Language = python ]
{
    from datetime import datetime
    from zoneinfo import ZoneInfo
    try:
        zone = ZoneInfo(timezone)
    except Exception:
        return ""
    return datetime.strptime(local, "%Y/%m/%d %H:%M").replace(tzinfo=zone).isoformat()
}

ClassMethod ToUtc(time As %String) As %String [ Language = python ]
{
    from datetime import datetime, timezone
    return datetime.fromisoformat(time).astimezone(timezone.utc).strftime("%Y-%m-%d %H:%M:%S")
}

}
