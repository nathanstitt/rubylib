require 'postgres'
require 'singleton'

require 'nas/time'
require 'nas/local_config'
require 'nas/money/Money'
require 'nas/db/comma'

module NAS

class DB 
    
    include Singleton

    attr_reader :last_sql, :conn

    NUMB_OID = 1700
    INT4_OID = 23
    TEXT_OID = 25
    BOOL_OID = 16
    TIME_OID = 701
    TME2_OID = 1114
    DATE_OID = 1082
    STRG_OID = 25
    REAL_OID = 700
    BINT_OID = 20
    OID_OID  = 26
    EXCEPTION = PGError

    module Conv
	def Conv.to_b( str )
	    if str[0] == 102
		false
	    else
		true
	    end
	end

	def Conv.to_t( str )
	    Time.at( str.to_i )
	end
    end


    def initialize
	@conn = PGconn.connect( LocalConfig::DB::HOST,
			       LocalConfig::DB::PORT,
			       LocalConfig::DB::OPTIONS,
			       LocalConfig::DB::TTY,
			       LocalConfig::DB::NAME,
			       LocalConfig::DB::USER,
			       LocalConfig::DB::PASS )
	@in_trans = false
    end

    def begin_transaction
	if ! @in_trans
	    @conn.exec( 'begin transaction' )
	else
	    raise 'Transaction already started'
	end
	@in_trans=true
    end

    def commit_transaction
	if @in_trans
	    @conn.exec( 'commit transaction' )
	else
	    raise 'Transaction not started'
	end
	@in_trans=false
    end

    def abort_transaction
	if @in_trans
	    @conn.exec( 'abort transaction' )
	else
	    raise 'Transaction not started'
	end
	@in_trans=false
    end

    def seq_value( seq )
	res = @conn.exec("select currval( #{DB.quote( seq )} )" )
	res.getvalue(0,0).to_i;
    end

    def insert( sqlstmt, seq )
	@last_sql = sqlstmt
	@conn.exec( sqlstmt )
	seq_value( seq )
    rescue PGError
	@conn.exec( 'abort transaction' ) if @in_trans
	raise $!
    end

    def reset_connection
	@conn.reset
    end

    def exec( sql )
	@last_sql = sql
	@conn.exec( sql )
    rescue PGError
	@conn.exec( 'abort transaction' ) if @in_trans
	raise $!
    end

    def DB.quote( val,surround=true )
	if  val.kind_of? String
    	    if surround
	       	PGconn.quote( val )
	    else
	   	PGconn.escape( val ) #val.to_s.gsub( /(['\'|"'])/ , '\\\\\1' )
	    end
	else
	    if surround
		"'" + val.to_s + "'"
	    else
	    	val.to_s
	    end
	end
    end

    def DB.date_trunc( type, field )
	'date_trunc(\'' + type + '\',' + field + ')'
    end
    
    def DB.epoch( field, rename=true, rename_as='' )
	ret= 'extract(epoch from ' + field + ')'
	if rename
	    ret += ' as '
	    rename_as=field if rename_as.empty?
	    ret += rename_as
	end
	ret
    end

    def DB.convert( oid_type, value, desc='')
	case oid_type
	when STRG_OID
	    value
	when INT4_OID
	    value.to_i
	when NUMB_OID
	    if value.nil?
		Money.new(0)
	    else
		Money.new(value)
	    end
	when BOOL_OID
	    if value[0] == 102
		false
	    else
		true
	    end
	when TIME_OID
	    Time.at( value.to_i )
	when TME2_OID
	    Time.at( value.to_i )
	when DATE_OID
	    Time.parse( value )
	when REAL_OID
	    value.to_f
	when BINT_OID
	    value.to_i
	when OID_OID
	    value.to_i
	else
	    raise 'Unkown DB type: ' + oid_type.to_s + ' : value is ' + value.to_s + ' : ' + desc.to_s
	end
    end

    def singleval( sqlstmt )
	@last_sql = sqlstmt
	res = @conn.exec( sqlstmt )
	if res.num_tuples > 0
	    DB.convert( res.type( 0 ), res.getvalue( 0, 0 ), sqlstmt )
	else
	    nil
	end
    rescue PGError
	@conn.exec( 'abort transaction' ) if @in_trans
	raise $!
    end


    def single_row(sqlstmt)

	ret=Array.new
	@last_sql = sqlstmt
	res = @conn.exec( sqlstmt )
	if res.num_tuples > 0
	    for i in 0..res.num_fields-1
		ret.push( DB.convert( res.type( i ), res.getvalue( 0, i ),sqlstmt ) )
		
	    end
	end
	ret
    end

    def dump( sqlstmt )
	res = @conn.exec( sqlstmt )
	printf("\n%s rows\n",res.num_tuples )
	for fld in res.fields
	    printf("%-15s",fld)
	end
	printf("\n")
	res.result.each do |tupl|
	    i=0
	    tupl.each do |fld|
		i+=1
		printf("%-15s",fld)
	    end
	    printf("\n")
	end
    rescue PGError
	@conn.exec( 'abort transaction' ) if @in_trans
	raise $!
    end

end


end # module nas
