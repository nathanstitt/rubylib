#!/usr/bin/ruby

require 'nas/db'
require 'nas/db/table_update'
require 'nas/db/comma'
require 'tempfile'
require 'net/ftp'
require 'optparse'

module NAS
class DB

class UpdateSlave

    METHODS = [ :get_files, :insert_files, :unlink_temp_files, :update_table ]

    def do( *methods )
	methods = METHODS if methods.empty?
	for meth in methods
	    method( meth ).call{ | ret | yield ret }
	end
	DB.instance.exec('VACUUM ANALYZE')
    end

    def table_updates
	TableUpdate.uncompleted do | update |
	    success = true
	    begin
		update.execute
	    rescue PGError
		yield [ false, $!.to_s + ' : ' + DB.instance.last_sql ]
		success = false
	    end
	    yield [ true , 'DB Update successfull' ] if success
	end
    end

    def initialize
	@files=Array.new
	LocalConfig::DB::MASTER_EXPORTS.each{ | name,pk | @files.push( [ name, "/tmp/#{name}-#{rand(1000).to_s}.sql.bz2", pk ] ) }
    end

    def get_files
	for name,location,pk in @files
	    success = true
	    msg = "Downloading: ftp://#{LocalConfig::DB::MASTER_SERVER}#{LocalConfig::DB::DUMPS_LOCATION}/#{name}.sql.bz2"
	    yield [ true, msg ]

	    begin
		ftp = Net::FTP.new( LocalConfig::DB::MASTER_SERVER )
		ftp.login( LocalConfig::DB::MASTER_USER, LocalConfig::DB::MASTER_PASS,1 )
		ftp.passive=true
		passes=0
		ftp.getbinaryfile( "#{LocalConfig::DB::DUMPS_LOCATION}/#{name}.sql.bz2", location, 4096 ) do | data |
		    passes += 1
		    yield [true, ( '|'*passes ) + ' ' + (passes*4096).to_s + ' bytes' ]
		end
		ftp.close
	    rescue Exception
		msg += "Failed - " + $!.to_s
	    end
	end
    end

    def insert_files
	for name,location,pk in @files
	    msg="Inserting  table #{name}_tmp - "
	    success=true
	    begin
		DB.instance.exec("drop table #{name}_temp" )
	    rescue PGError
	    end
	    command = "bzcat #{location} | psql --quiet -U #{LocalConfig::DB::USER} #{LocalConfig::DB::NAME} 2> /dev/null"
	    res=system(command)
	    if res
		msg+= "OK\n"
	    else
		success = false
		msg += "Failed.  Command was: #{command}\n"
	    end
	    yield [ true, msg ]
	end
    end

    def unlink_temp_files
	for name,location,pk in @files
	    msg = "Removing temporary file for #{name} - "
	    success = true
	    begin
		File.unlink( location )
	    rescue Errno::ENOENT
		msg += "Failed ( #{location} ) #{$!.to_s}"
		success=false
	    end
	    msg += 'OK' if success
	    yield [ success,msg ]
	end
    end


    def update_table
	comma = DB::Comma.new

	for name,location,pk in @files
	    @fields=Array.new
	    sql="select * from #{name}_temp limit 1"
	    res=DB.instance.exec(sql)
	    for i in 0..res.num_fields-1
		@fields.push( res.fieldname( i ) )
	    end

	    comma.reset
	    if name != 'table_update'
		begin
		    msg = "Updating records for #{name} - "
		    success = true

		    @fields.delete 'id' 
		    sql="update #{name} set "
		    @fields.each{ |fn| sql += "#{comma.to_s}#{fn}=#{name}_temp.#{fn} " }
		    sql+="where #{name}.#{pk} = #{name}_temp.#{pk}";
		    DB.instance.exec( sql )
		rescue PGError
		    msg += "Failed #{$!.to_s} - sql: #{DB.instance.last_sql}"
		    success = false
		    yield [ false, msg ]
		end
		yield [ true, msg + 'OK' ] if success
	    end
	    begin
		success = true

		msg="Inserting records for #{name} - "
		comma.reset
		sql="insert into #{name} ("
		@fields.each{ |fn| sql += "#{comma.to_s}#{fn}" }
		sql+=') select '
		comma.reset
		@fields.each{ |fn| sql += "#{comma.to_s}#{name}_temp.#{fn}" }
		sql+=" from #{name}_temp where not exists( select 1 from #{name} where #{name}_temp.#{pk} = #{name}.#{pk} )"
		DB.instance.exec( sql )
		DB.instance.exec("create index #{name}_temp_indx1 on #{name}_temp(#{pk})")
	    rescue PGError
		success=false
		msg += "Failed #{$!.to_s} - sql: #{DB.instance.last_sql}"
		yield [ false, msg ]
	    end
	    yield [ true, msg + 'OK' ] if success
	    if name == 'table_updates'
		table_updates{ | res | yield res }
	    end
	end

    end

end # class UpdateSlave

end # class DB

end # module NAS

if __FILE__ == $0
    quiet = false

    ARGV.options do |q|p
	q.def_option('--help', 'show this message') { puts q; puts ARGV; exit(0) }
	q.def_option('--quiet','only display error messages'){ quiet = true }
	q.parse!
    end or exit(1)

    cu = NAS::DB::UpdateSlave.new

    if quiet
	cu.do { | success,msg | 
	    puts msg if ! success
	}
    else
	cu.do { | success,msg | 
	    puts msg
	}
    end

end

if __FILE__ == $0
  
    cu.do { | success,msg | 
	puts msg #if ! success
    }
end
