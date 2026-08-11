# 🔍 UVM SPI / I2C Verification

**SPI**와 **I2C** Master/Slave RTL을 각각 설계하고, **UVM(sequence → driver → monitor → scoreboard/coverage)** 기반 검증 환경으로 기능 검증한 프로젝트입니다. Verdi 시뮬레이션·Functional Coverage뿐 아니라 **Saleae Logic Analyzer**로 FPGA 실측 파형까지 확인해 simulation과 hardware의 정합성을 검증했습니다.

> 온디바이스 AI 시스템반도체설계 2기 프로젝트 (2026.06.11 ~ 2026.06.18, 개인 프로젝트)

## 📌 Overview

| 항목 | 내용 |
|---|---|
| 언어 | SystemVerilog, Verilog HDL |
| 검증 방법론 | UVM |
| Simulator | VCS / Verdi |
| FPGA Board | Digilent Basys3 (Vivado) |
| 측정 장비 | Saleae Logic Analyzer |
| SPI 주요 신호 | SCLK, MOSI, MISO, SS_N (Mode 0: CPOL=0, CPHA=0) |
| I2C 주요 신호 | SCL, SDA (Open-Drain) |
| 검증 항목 | SPI: tx_data/rx_data/done/loopback/coverage, I2C: tx_data/rx_data/ack_ok/expect_nack/done/coverage |
| 최종 결과 | SPI/I2C Scoreboard 전부 PASS, **Functional Coverage 100%** |

## ✨ Features

- **SPI/I2C 독립 UVM 환경**: `sequence → sequencer → driver → interface → DUT → monitor → scoreboard/coverage` 구조를 SPI/I2C 각각 구성
- **SPI Loopback 검증**: Mode 0 기준 SCLK edge에서 MOSI/MISO 송수신을 검증하고, scoreboard는 `rx_data`를 **이전** `tx_data`와 비교 (loopback 특성 반영)
- **I2C ACK/NACK 검증**: sequence item에 `expect_nack` 필드를 추가하고 `uvm_config_db`로 scoreboard까지 전달해 정상/의도된 NACK 시나리오를 모두 판정
- **Board-level 구조**: Master 보드(button_debounce + Master Controller + Master + 7-seg)와 Slave 보드(Slave + Slave Controller + 7-seg)로 나눈 실제 FPGA 2-Board 구성
- **Functional Coverage 100%**: SPI(`cp_tx_data/cp_rx_data/cp_done/cx_tx_done`), I2C(`cp_tx_data/cp_ack/cp_done/cx_data_ack`) 모두 커버리지 누락 없이 달성
- **Simulation ↔ FPGA 정합성 검증**: Verdi에서 확인한 SPI/I2C 프로토콜 타이밍이 실제 Logic Analyzer 파형에서도 동일하게 관찰됨을 확인

## 🏗️ Architecture

### UVM Verification Flow
![UVM Block Diagram](images/UVM_block_diagram.png)

`sequence → agent(sequencer/driver/monitor) → scoreboard/coverage` 구조이며, Interface를 경계로 위쪽은 Software(UVM), 아래쪽은 Hardware(DUT)로 분리했습니다.

### SPI Master/Slave Board
![SPI Block Diagram](images/SPI_block_diagram.png)

| SPI Master FSM | SPI Slave FSM |
|---|---|
| ![SPI Master](images/SPI_Master.png) | ![SPI Slave](images/SPI_Slave.png) |

### I2C Master/Slave Board
![I2C Block Diagram](images/I2C_block_diagram.png)

| I2C Master FSM | I2C Master Controller (Sequencer) | I2C Slave FSM |
|---|---|---|
| ![I2C Master](images/I2C_Master.png) | ![I2C Master Controller](images/I2C_Master_Controller.png) | ![I2C Slave](images/I2C_Slave.png) |

## 📁 구성 파일

```
spi/
  rtl/    spi_master.sv, spi_master_controller.sv, spi_slave.sv,
          spi_slave_controller.sv, top_spi_master.sv, button_debounce.sv
  uvm/    spi_pkg.sv, spi_if.sv, spi_seq_item.sv, spi_sequence.sv,
          spi_driver.sv, spi_monitor.sv, spi_scoreboard.sv, spi_coverage.sv,
          spi_agent.sv, spi_env.sv, spi_test.sv, tb_top.sv

i2c/
  rtl/    I2C_master.sv, I2C_master_controller.sv, I2C_slave_controller.sv,
          I2C_slave_top.sv, top_i2c_master.sv, top_i2c_slave.sv, button_debounce.sv
  uvm/    i2c_pkg.sv, i2c_if.sv, i2c_seq_item.sv, i2c_sequence.sv,
          i2c_driver.sv, i2c_monitor.sv, i2c_scoreboard.sv, i2c_coverage.sv,
          i2c_agent.sv, i2c_env.sv, i2c_test.sv, tb_top_i2c.sv
```

## 🔍 Protocol Timing 분석

### SPI
| 전체 프로토콜 (Mode 0) | Mode 0 vs Mode 1 (CPHA) | Mode 0 vs Mode 2 (CPOL) |
|---|---|---|
| ![SPI full protocol](images/SPI_full_protocol.png) | ![Mode0 vs Mode1](images/SPI_mode0_vs_mode1.png) | ![Mode0 vs Mode2](images/SPI_mode0_vs_mode2.png) |

| Master FSM: START 첫 비트 출력 | Slave SCLK 2-FF 동기화 (rise/fall 검출) | half_tick 분주 및 SCLK 생성 |
|---|---|---|
| ![Master FSM START](images/SPI_master_fsm_start.png) | ![Slave SCLK Sync](images/SPI_slave_sclk_sync.png) | ![half_tick](images/SPI_half_tick.png) |

### I2C
| START/STOP 조건 | 1비트 전송 구조 | 전체 Write 트랜잭션 |
|---|---|---|
| ![I2C start/stop](images/I2C_start_stop.png) | ![I2C 1bit transfer](images/I2C_1bit_transfer.png) | ![I2C Write Transaction](images/I2C_write_transaction.png) |

| Master FSM: qtr_tick/step/SCL 관계 | ACK vs NACK 비교 |
|---|---|
| ![Master FSM Timing](images/I2C_master_fsm_timing.png) | ![ACK vs NACK](images/I2C_ack_vs_nack.png) |

## 📊 UVM Verification Results

### SPI — Scoreboard PASS & Functional Coverage 100%
| Waveform (loopback tx/rx 정렬) | Coverage (cp_done/cp_rx_data/cp_tx_data/cx_tx_done) |
|---|---|
| ![SPI UVM waveform](images/SPI_uvm_waveform.png) | ![SPI UVM coverage](images/SPI_uvm_coverage.png) |

### I2C — Scoreboard PASS & Functional Coverage 100%
| Waveform (Master/Slave 상태 정렬) | Coverage (cp_ack/cp_done/cp_tx_data/cx_data_ack) |
|---|---|
| ![I2C UVM waveform](images/I2C_uvm_waveform_final.png) | ![I2C UVM coverage](images/I2C_uvm_coverage_final.png) |

NACK 시나리오까지 반영된 Cross Coverage 결과 (data × ack_fail/ack_ok 전 조합 hit):

![I2C NACK Coverage](images/I2C_nack_coverage.png)

## 🛠️ Trouble Shooting

| 문제 | 원인 | 해결 |
|---|---|---|
| SPI monitor의 tx_data 캡처 타이밍 오류로 scoreboard mismatch | Loopback 구조에서 현재 rx_data는 **이전** transaction의 tx_data와 대응되는데, monitor가 현재 tx/rx를 같은 transaction으로 묶음 | monitor capture timing 조정 + scoreboard가 `prev_tx`를 expected value로 사용하도록 수정 |
| SPI coverage가 100%에 도달하지 않음 | Random sequence만으로는 제한된 simulation 횟수 내에 모든 corner bin이 반드시 발생한다고 보장 못함 | corner sequence(loopback/wr_rd 등) 추가 + coverage DB merge로 누락 bin 보완 |
| I2C START 조건 생성 타이밍 오류 | SCL이 HIGH로 안정화되기 전에 SDA가 LOW로 내려가 정확한 START condition으로 해석 안 될 위험 | START 상태를 step 단위로 분리해 SCL HIGH 확보 후 SDA falling edge 생성 |
| I2C transaction이 계속 NACK 응답, ADDR_ACK에서 멈춤 | `I2C_Master_Controller.sv`의 SLAVE_ADDR와 `I2C_slave_top.sv`의 my_addr 파라미터 불일치 | 인스턴스화 시 두 파라미터를 일치하도록 수정 |
| `expect_nack` 플래그가 scoreboard에 전달되지 않아 NACK 테스트가 FAIL로 오판정 | UVM monitor는 관찰 결과로 새 transaction item을 생성하므로 sequence item에 설정한 값이 monitor item으로 자동 전달되지 않음 | `uvm_config_db`로 `expect_nack` 값을 scoreboard까지 전달, 이 값 기준으로 ACK/NACK 판정 분기 |
| I2C 0xFF 데이터가 coverage에 반영되지 않아 100% 미달성 | increment sequence의 마지막 transaction이 monitor/coverage collector에 전달되기 전에 simulation 종료 | sequence 종료 후 delay를 추가해 마지막 transaction이 전달될 시간 확보 |

## 🗓️ 진행 일지

| 날짜 | 내용 |
|---|---|
| 06.11 | SPI/I2C timing, transaction, clocking block, coverage 항목 정의 |
| 06.12 | SPI RTL 설계 (spi_master/spi_slave, controller, board-level data path) |
| 06.13 | SPI UVM 구축 (sequence/monitor/scoreboard/coverage), Verdi 검증 |
| 06.14 | I2C RTL 설계 (Master/Slave, SDA open-drain, START/STOP, ACK/NACK) |
| 06.15 | I2C UVM 구축 및 NACK scenario 검증 |
| 06.16 | Verdi waveform, Logic Analyzer, FPGA test 결과 분석/정리, Coverage 100% 달성 |
| 06.17 | 발표 PPT, 최종 소스코드 패키지 정리, 제출자료 점검 |
| 06.18 | 최종 발표 및 완료보고서 제출 |

## ⚙️ Design Environment

- Language: SystemVerilog, Verilog HDL
- Verification Methodology: UVM
- Simulator: VCS, Verdi
- FPGA Board: Digilent Basys3 (Vivado)
- Measurement Tool: Saleae Logic Analyzer
