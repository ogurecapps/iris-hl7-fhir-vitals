Class VitalsGateway.Message.Rejection Extends Ens.StreamContainer
{

Property Reason As %String(VALUELIST = ",UNSUPPORTED_FORMAT,UNKNOWN_PATIENT,BAD_FORMAT,BAD_TIMEZONE,FUTURE_DATE,OUT_OF_RANGE,SYS_LE_DIA");

Property Row As %String(MAXLEN = "");

}
