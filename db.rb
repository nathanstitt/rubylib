require 'postgres'
require 'local_config'
require 'singleton'

class String
    def to_b
	if downcase[0] == 102
	    false
	else
	    true
	end
    end
end


class DB 
    
    include Singleton

    attr_reader :last_sql
    NUMERICOID = 1700
    INT4OID = 23
    TEXTOID = 25
    BOOLOID = 16

    def initialize
	@conn = PGconn.connect( LocalConfig::DB::HOST,
			       LocalConfig::DB::PORT,
			       LocalConfig::DB::OPTIONS,
			       LocalConfig::DB::TTY,
			       LocalConfig::DB::DB,
			       LocalConfig::DB::USER,
			       LocalConfig::DB::PASS )
    end

  def seq_value( seq )
      res = @conn.exec("select currval(" + DB.quote( seq ) + ")" )
      res.getvalue(0,0).to_i;
  end

  def insert( sqlstmt, seq )
      @conn.exec( sqlstmt )
      seq_value( seq )
  end

  def exec( sql )
      @last_sql = sql
      @conn.exec( sql )
  end

  def DB.quote( val,surround=true )
      if  val.kind_of? Numeric   	
	  val.to_s
      else
	  if surround
	      '\''+val.to_s.gsub( /(['\'|"'])/ , '\\\\\1' )+'\''
	  else
	      val.to_s.gsub( /(['\'|"'])/ , '\\\\\1' )
	  end
      end
  end

  def DB.type( key )
      if key == NUMERICOID
	  'to_f'
      elsif key == INT4OID
	  'to_i'
      elsif key == BOOLOID
	  'to_b'
      else
	  'to_s'
      end
  end

  def singleval( sqlstmt )
      @last_sql = sqlstmt
      res = @conn.exec( sqlstmt )
      if res.num_tuples > 0
	  res.getvalue( 0, 0 ).send( DB.type( 0 ) )
      else
	  nil
      end
  end


  def dump( sqlstmt )
      res = @conn.exec( sqlstmt )
      printf("\n%s rows\n",res.num_tuples )
      for fld in res.fields
	  printf("%-15s",fld)
      end
      printf("\n")
      
      res.result.each do |tupl|
	  tupl.each do |fld|
	      printf("%-15s",fld)
	  end
	  printf("\n")
      end
  end

end


