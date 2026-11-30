#include "libsemigroups_julia.hpp"

#include <libsemigroups/bmat8.hpp>
#include <libsemigroups/cong-class.hpp>
#include <libsemigroups/froidure-pin.hpp>
#include <libsemigroups/kambites-class.hpp>
#include <libsemigroups/knuth-bendix-class.hpp>
#include <libsemigroups/presentation.hpp>
#include <libsemigroups/to-presentation.hpp>
#include <libsemigroups/todd-coxeter-class.hpp>
#include <libsemigroups/transf.hpp>
#include <libsemigroups/types.hpp>
#include <string>

namespace libsemigroups_julia {

  namespace {

    // Register the conversion for one concrete FroidurePin<E> instantiation.
    template <typename E>
    void define_froidure_pin_to_presentation(jl::Module& m) {
      using FP = libsemigroups::FroidurePin<E>;
      m.method("to_presentation_word", [](FP& self) {
        return libsemigroups::to<
            libsemigroups::Presentation<libsemigroups::word_type>>(self);
      });
      m.method("to_presentation_string", [](FP& self) {
        return libsemigroups::to<libsemigroups::Presentation<std::string>>(
            self);
      });
    }

  }  // namespace

  void define_to_presentation(jl::Module& m) {
    // Presentation<word_type> <-> Presentation<std::string>, relabelling the
    // letters by alphabet position (libsemigroups::v4::to; the libsemigroups
    // namespace-level versions are deprecated).
    m.method(
        "to_presentation_string",
        [](libsemigroups::Presentation<libsemigroups::word_type> const& p) {
          return libsemigroups::v4::to<
              libsemigroups::Presentation<std::string>>(p);
        });
    m.method("to_presentation_word",
             [](libsemigroups::Presentation<std::string> const& p) {
               return libsemigroups::v4::to<
                   libsemigroups::Presentation<libsemigroups::word_type>>(p);
             });

    // Presentation<Word> to InversePresentation<Word>, for both word types.
    // Copying an InversePresentation is done with its copy constructor on
    // the Julia side, so only the Presentation overloads are needed here.
    m.method(
        "to_inverse_presentation",
        [](libsemigroups::Presentation<libsemigroups::word_type> const& p) {
          return libsemigroups::v4::to<libsemigroups::InversePresentation>(p);
        });
    m.method("to_inverse_presentation",
             [](libsemigroups::Presentation<std::string> const& p) {
               return libsemigroups::v4::to<libsemigroups::InversePresentation>(
                   p);
             });
    // Congruence, Kambites, ToddCoxeter, or KnuthBendix to Presentation.
    m.method("to_presentation_word",
             [](libsemigroups::Congruence<libsemigroups::word_type>& c) {
               return libsemigroups::to<
                   libsemigroups::Presentation<libsemigroups::word_type>>(c);
             });
    m.method(
        "to_presentation_string",
        [](libsemigroups::Congruence<std::string>& c) {
          return libsemigroups::to<libsemigroups::Presentation<std::string>>(c);
        });
    m.method("to_presentation_word",
             [](libsemigroups::Congruence<std::string>& c) {
               return libsemigroups::to<
                   libsemigroups::Presentation<libsemigroups::word_type>>(c);
             });
    m.method(
        "to_presentation_string",
        [](libsemigroups::Congruence<libsemigroups::word_type>& c) {
          return libsemigroups::to<libsemigroups::Presentation<std::string>>(c);
        });
    m.method("to_presentation_word",
             [](libsemigroups::Kambites<libsemigroups::word_type>& k) {
               return libsemigroups::to<
                   libsemigroups::Presentation<libsemigroups::word_type>>(k);
             });
    m.method(
        "to_presentation_string", [](libsemigroups::Kambites<std::string>& k) {
          return libsemigroups::to<libsemigroups::Presentation<std::string>>(k);
        });
    m.method("to_presentation_word",
             [](libsemigroups::Kambites<std::string>& k) {
               return libsemigroups::to<
                   libsemigroups::Presentation<libsemigroups::word_type>>(k);
             });
    m.method(
        "to_presentation_string",
        [](libsemigroups::Kambites<libsemigroups::word_type>& k) {
          return libsemigroups::to<libsemigroups::Presentation<std::string>>(k);
        });
    m.method("to_presentation_word",
             [](libsemigroups::ToddCoxeter<libsemigroups::word_type>& tc) {
               return libsemigroups::to<
                   libsemigroups::Presentation<libsemigroups::word_type>>(tc);
             });
    m.method(
        "to_presentation_string",
        [](libsemigroups::ToddCoxeter<std::string>& tc) {
          return libsemigroups::to<libsemigroups::Presentation<std::string>>(
              tc);
        });
    m.method("to_presentation_word",
             [](libsemigroups::ToddCoxeter<std::string>& tc) {
               return libsemigroups::to<
                   libsemigroups::Presentation<libsemigroups::word_type>>(tc);
             });
    m.method(
        "to_presentation_string",
        [](libsemigroups::ToddCoxeter<libsemigroups::word_type>& tc) {
          return libsemigroups::to<libsemigroups::Presentation<std::string>>(
              tc);
        });
    m.method("to_presentation_word",
             [](libsemigroups::KnuthBendix<libsemigroups::word_type>& kb) {
               return libsemigroups::to<
                   libsemigroups::Presentation<libsemigroups::word_type>>(kb);
             });
    m.method(
        "to_presentation_string",
        [](libsemigroups::KnuthBendix<std::string>& kb) {
          return libsemigroups::to<libsemigroups::Presentation<std::string>>(
              kb);
        });
    m.method("to_presentation_word",
             [](libsemigroups::KnuthBendix<std::string>& kb) {
               return libsemigroups::to<
                   libsemigroups::Presentation<libsemigroups::word_type>>(kb);
             });
    m.method(
        "to_presentation_string",
        [](libsemigroups::KnuthBendix<libsemigroups::word_type>& kb) {
          return libsemigroups::to<libsemigroups::Presentation<std::string>>(
              kb);
        });

    // FroidurePin<E> to Presentation<word_type> for all 10 E instantiations.
    define_froidure_pin_to_presentation<libsemigroups::Transf<0, uint8_t>>(m);
    define_froidure_pin_to_presentation<libsemigroups::Transf<0, uint16_t>>(m);
    define_froidure_pin_to_presentation<libsemigroups::Transf<0, uint32_t>>(m);
    define_froidure_pin_to_presentation<libsemigroups::PPerm<0, uint8_t>>(m);
    define_froidure_pin_to_presentation<libsemigroups::PPerm<0, uint16_t>>(m);
    define_froidure_pin_to_presentation<libsemigroups::PPerm<0, uint32_t>>(m);
    define_froidure_pin_to_presentation<libsemigroups::Perm<0, uint8_t>>(m);
    define_froidure_pin_to_presentation<libsemigroups::Perm<0, uint16_t>>(m);
    define_froidure_pin_to_presentation<libsemigroups::Perm<0, uint32_t>>(m);
    define_froidure_pin_to_presentation<libsemigroups::BMat8>(m);
  }

}  // namespace libsemigroups_julia
