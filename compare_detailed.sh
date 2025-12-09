#!/bin/bash

echo "╔══════════════════════════════════════════════════════════════╗"
echo "║     SO SÁNH CHI TIẾT ACTUAL OUTPUT VS EXPECTED OUTPUT       ║"
echo "╚══════════════════════════════════════════════════════════════╝"
echo ""

tests=(
    "sched"
    "sched_0"
    "sched_1"
    "os_sc"
    "os_syscall"
    "os_syscall_list"
    "os_0_mlq_paging"
    "os_1_mlq_paging"
    "os_1_mlq_paging_small_1K"
    "os_1_mlq_paging_small_4K"
    "os_1_singleCPU_mlq"
    "os_1_singleCPU_mlq_paging"
)

for test in "${tests[@]}"; do
    echo "═══════════════════════════════════════════════════════════════"
    echo "TEST: $test"
    echo "═══════════════════════════════════════════════════════════════"
    
    # Run test
    ./os "$test" > "test_results/${test}.out" 2>&1
    
    # Get line counts
    expected_lines=$(wc -l < "output/${test}.output" 2>/dev/null || echo "0")
    actual_lines=$(wc -l < "test_results/${test}.out" 2>/dev/null || echo "0")
    
    # Get process counts
    expected_loaded=$(grep -c "Loaded a process" "output/${test}.output" 2>/dev/null || echo "0")
    actual_loaded=$(grep -c "Loaded a process" "test_results/${test}.out" 2>/dev/null || echo "0")
    
    expected_finished=$(grep -c "has finished" "output/${test}.output" 2>/dev/null || echo "0")
    actual_finished=$(grep -c "has finished" "test_results/${test}.out" 2>/dev/null || echo "0")
    
    # Get CPU counts
    cpus=$(head -1 "input/$test" | awk '{print $2}')
    expected_stopped=$(grep -c "CPU.*stopped" "output/${test}.output" 2>/dev/null || echo "0")
    actual_stopped=$(grep -c "CPU.*stopped" "test_results/${test}.out" 2>/dev/null || echo "0")
    
    # Display comparison
    echo ""
    echo "📊 THỐNG KÊ:"
    printf "   Lines:     Expected=%3d | Actual=%3d | Diff=%+d\n" \
           $expected_lines $actual_lines $((actual_lines - expected_lines))
    printf "   Loaded:    Expected=%3d | Actual=%3d | Match=%s\n" \
           $expected_loaded $actual_loaded $([ $expected_loaded -eq $actual_loaded ] && echo "✓" || echo "✗")
    printf "   Finished:  Expected=%3d | Actual=%3d | Match=%s\n" \
           $expected_finished $actual_finished $([ $expected_finished -eq $actual_finished ] && echo "✓" || echo "✗")
    printf "   CPUs stop: Expected=%3d | Actual=%3d | Match=%s\n" \
           $expected_stopped $actual_stopped $([ $expected_stopped -eq $actual_stopped ] && echo "✓" || echo "✗")
    
    # Check for differences
    echo ""
    echo "🔍 PHÂN TÍCH SỰ KHÁC BIỆT:"
    
    # Debug output check
    expected_debug=$(grep -c "liballoc\|libwrite\|libread\|libfree\|print_pgtbl" "output/${test}.output" 2>/dev/null || echo "0")
    actual_debug=$(grep -c "liballoc\|libwrite\|libread\|libfree\|print_pgtbl" "test_results/${test}.out" 2>/dev/null || echo "0")
    
    if [ $expected_debug -gt 0 ] && [ $actual_debug -eq 0 ]; then
        echo "     Thiếu debug output: Expected có $expected_debug dòng debug, Actual có 0"
    fi
    
    # ERROR messages check
    error_count=$(grep -c "\[ERROR\]" "test_results/${test}.out" 2>/dev/null || echo "0")
    if [ $error_count -gt 0 ]; then
        echo "     Có $error_count dòng [ERROR] messages trong actual output"
    fi
    
    # Scheduling differences
    expected_dispatches=$(grep -c "Dispatched process" "output/${test}.output" 2>/dev/null || echo "0")
    actual_dispatches=$(grep -c "Dispatched process" "test_results/${test}.out" 2>/dev/null || echo "0")
    
    if [ $expected_dispatches -ne $actual_dispatches ]; then
        echo "     Số lần dispatch khác: Expected=$expected_dispatches, Actual=$actual_dispatches"
    fi
    
    # Overall status
    echo ""
    if [ $expected_loaded -eq $actual_loaded ] && [ $expected_finished -eq $actual_finished ] && [ $expected_stopped -eq $actual_stopped ]; then
        echo " FUNCTIONAL: Hoàn toàn đúng (tất cả processes loaded và finished)"
    else
        echo " FUNCTIONAL: Có vấn đề về logic"
    fi
    
    echo ""
done

echo "═══════════════════════════════════════════════════════════════"
echo "HOÀN THÀNH SO SÁNH TẤT CẢ TESTS"
echo "═══════════════════════════════════════════════════════════════"
