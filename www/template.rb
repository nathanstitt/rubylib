require 'eruby'
require 'nas/error'

module NAS

module WWW


class Template
    COMPILER = ERuby::Compiler.new
    class DevNull
	def write(str)	end
    end
    DEVNULL = DevNull.new
    NONE=0

    def header=( file, rooted = true )
	if file == NONE
	    @header = NONE
	else
	    file = NAS::LocalConfig::TEMPLATE_ROOT + file if rooted
	    @header=COMPILER.compile_file(  File.new( file ) )
	end
    end

    def footer=( file, rooted = true )
	if file == NONE
	    @footer = NONE
	else
	    file = NAS::LocalConfig::TEMPLATE_ROOT + '/' + file if rooted
	    @footer=COMPILER.compile_file(  File.new( file ) )
	end
    end

    def header
	if @header != NONE && ! $r.html_header_sent
	    if @header
		eval_file(@header)
	    else
		NAS::WWW::HTML_HEADER.output
	    end
	end
    end

    def footer
	if @footer != NONE && ! $r.html_footer_sent
	    if @footer
		eval_file(@footer)
	    else
		NAS::WWW::HTML_FOOTER.output
	    end
	end
    end

    def output_all( http_header=true )
	$r.std_header if http_header && ! $r.header_sent
	header
	output
	footer
        NAS::LocalConfig::HTTP_OK
    end

    def compiled_contents
	@compiled_file
    end

    def eval_file( str )
	begin
	    eval( str,binding )
	rescue Exception=>e
	    raise NAS::Error::TemplateOutput.new( @file_name.to_s, e )
	end
	NAS::LocalConfig::HTTP_OK
    end

    def initialize( file, rooted = true )
	file = NAS::LocalConfig::TEMPLATE_ROOT + file if rooted
	@file_name = file
	reload
    end


    def reload
	file = File.new( @file_name )
	oldout = $stdout
	$stdout=DEVNULL
	str=file.gets("\n")
	if str
	    str = COMPILER.compile_string( str )
	    begin
		eval(str, binding )
	    rescue Exception => e
	    end
	    $stdout=oldout
	    file.rewind
	end
	@compiled_file = COMPILER.compile_file( file )
    end

    def output
	reload # FIXME THIS IS ONLY FOR DEBUGING
	return eval_file( @compiled_file )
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

