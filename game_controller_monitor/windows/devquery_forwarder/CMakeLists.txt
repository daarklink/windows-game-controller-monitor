cmake_minimum_required(VERSION 3.14)

# See devquery_forwarder.cpp for why this tiny library exists.
add_library(devquery_forwarder SHARED "devquery_forwarder.cpp")
apply_standard_settings(devquery_forwarder)
