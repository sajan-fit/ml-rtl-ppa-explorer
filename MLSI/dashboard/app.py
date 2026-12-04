
import streamlit as st
import pandas as pd
import joblib

from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
MODEL_DIR = ROOT / "models"

st.set_page_config(
    page_title="ML VLSI Optimizer",
    page_icon="⚡",
    layout="wide"
)

st.title("⚡ ML-Assisted RTL Design Optimization")
st.write("Predict and compare Area, Delay and Power.")

bit_width = st.selectbox(
    "Select Bit Width",
    [8, 16, 32, 64]
)

st.subheader("Enter gate counts")

gate_counts = {
    "RCA": st.number_input(
        "RCA gates", min_value=1, value=40
    ),
    "CLA": st.number_input(
        "CLA gates", min_value=1, value=55
    ),
    "CSLA": st.number_input(
        "CSLA gates", min_value=1, value=65
    )
}

if st.button("Predict and Compare"):

    results = []

    for circuit, gates in gate_counts.items():

        input_data = pd.DataFrame([{
            "circuit": circuit,
            "bit_width": bit_width,
            "gates": gates
        }])

        row = {"Circuit": circuit}

        for target in ["area", "delay", "power"]:

            model = joblib.load(
                MODEL_DIR / f"{target}_model.pkl"
            )

            row[target.capitalize()] = float(
                model.predict(input_data)[0]
            )

        results.append(row)

    result_df = pd.DataFrame(results)

    st.subheader("Predicted PPA Results")
    st.dataframe(result_df, use_container_width=True)

    st.bar_chart(
        result_df.set_index("Circuit")
    )

    st.info(
        "These are ML predictions, not verified physical "
        "measurements. Validate recommendations using synthesis "
        "and power analysis."
    )
