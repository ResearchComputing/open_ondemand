require "tempfile"
require "fileutils"

Rails.application.config.after_initialize do
  begin
    storage_file = File.join(Dir.home, ".storage.txt")

    # Remove stale storage data from previous sessions
    FileUtils.rm_f(storage_file)

    Tempfile.create(".storage-", Dir.home) do |file|
      success = system(
        "/usr/bin/timeout", "10s",
        "/curc/sw/curc-quota/latest/bin/curc-quota",
        out: file
      )

      file.close

      if success
        File.rename(file.path, storage_file)
      else
        Rails.logger.warn("CURC quota command failed")
      end
    end
  rescue StandardError => e
    Rails.logger.warn("CURC quota collection failed: #{e.message}")
  end
end
