


require 'eruby'

module WWW

class Template
    COMPILER = ERuby::Compiler.new

    def initialize( file, rooted = true )
	file = DEF::TEMPLATE_ROOT + file if rooted
	@compiled_file = COMPILER.compile_file( File.new( file ) )
	@file_name = file
    end

    def output
	eval( @compiled_file )
	DEF::HTTP_OK
    end

    def Template.output( file, rooted = true )
	file = DEF::TEMPLATE_ROOT + file if rooted
	ERuby::import( file )
	DEF::HTTP_OK
    end

end # class Template


end # module WWW
