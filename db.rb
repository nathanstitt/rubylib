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


class DB  < PGconn
    
    include Singleton

    attr_reader :last_sql
    NUMERICOID = 1700
    INT4OID = 23
    TEXTOID = 25
    BOOLOID = 16

    def initialize
puts 'DB-Conn to: ' + LocalConfig::PG::HOST

	PGconn.connect( LocalConfig::PG::HOST,
		       LocalConfig::PG::PORT,
		       LocalConfig::PG::OPTIONS,
		       LocalConfig::PG::TTY,
		       LocalConfig::PG::DB,
		       LocalConfig::PG::PASS )
exec('select * from sku limit 1')
    end

  def seq_value( seq )
      res = self.exec("select currval(" + DB.quote( seq ) + ")" )
      res.getvalue(0,0).to_i;
  end

  def insert( sqlstmt, seq )
      exec( sqlstmt )
      seq_value( seq )
  end

  def exec( sql )
      @last_sql = sql
      super( sql )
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
      res = self.exec( sqlstmt )
      if res.num_tuples > 0
	  res.getvalue( 0, 0 ).send( DB.type( 0 ) )
      else
	  nil
      end
  end


  def dump( sqlstmt )
      res = self.exec( sqlstmt )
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


