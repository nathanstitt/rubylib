require 'nas/pdf'
require 'nas/pdf/version'

module NAS

module PDF
  class Document
    def initialize(version = PDF::VERSION_14)
      @version = version
      @contents = []
    end

    def as_pdf
      res = @version.as_pdf
      res << "%âãÏÓ\n"  # Ensure "binary" detection.
    end
  end
end

end # module NAS
