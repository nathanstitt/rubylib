require 'eruby'
require 'nas/error'

module NAS

module WWW

class Template
    COMPILER = ERuby::Compiler.new

    def initialize( file, rooted = true )
	file = NAS::LocalConfig::TEMPLATE_ROOT + file if rooted
	@file_name = file
	reload
    end

    def reload
	@compiled_file = COMPILER.compile_file( File.new( @file_name ) )
    end

    def output
	reload # FIXME THIS IS ONLY FOR DEBUGING
	begin
	    eval( @compiled_file )
	rescue  Exception
	    raise TemplateOutputError.new( @file_name, $! )
	end
	NAS::LocalConfig::HTTP_OK
    end

    def Template.output( file, rooted = true )
	file = NAS::LocalConfig::TEMPLATE_ROOT + file if rooted
	begin
	    ERuby::import( file )
	rescue  Exception
	    raise TemplateOutputError.new( @file_name, $! )
	end
	NAS::LocalConfig::HTTP_OK
    end

end # class Template

end # module WWW

end # module NAS

