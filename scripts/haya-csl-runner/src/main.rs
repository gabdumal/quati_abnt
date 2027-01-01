use std::env;
use std::fs;
use std::path::PathBuf;
use std::process::ExitCode;

use quati_haya_csl_runner::render_bibliography;

fn main() -> ExitCode {
    let arguments: Vec<PathBuf> = env::args_os().skip(1).map(PathBuf::from).collect();
    if arguments.len() != 2 {
        eprintln!("Usage: quati-haya-csl-runner <bibliography.bib> <style.csl>");
        return ExitCode::from(2);
    }

    let bibliography = match fs::read_to_string(&arguments[0]) {
        Ok(source) => source,
        Err(error) => {
            eprintln!(
                "Could not read bibliography {}: {error}",
                arguments[0].display()
            );
            return ExitCode::FAILURE;
        }
    };
    let csl = match fs::read_to_string(&arguments[1]) {
        Ok(source) => source,
        Err(error) => {
            eprintln!("Could not read CSL {}: {error}", arguments[1].display());
            return ExitCode::FAILURE;
        }
    };

    match render_bibliography(&bibliography, &csl) {
        Ok(output) => match serde_json::to_string_pretty(&output) {
            Ok(json) => {
                println!("{json}");
                ExitCode::SUCCESS
            }
            Err(error) => {
                eprintln!("Could not serialize renderer output as JSON: {error}");
                ExitCode::FAILURE
            }
        },
        Err(error) => {
            eprintln!("{error}");
            ExitCode::FAILURE
        }
    }
}
